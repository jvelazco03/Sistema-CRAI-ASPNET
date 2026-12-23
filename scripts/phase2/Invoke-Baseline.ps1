# Run only on a disposable local Windows test environment, never production.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location $root
$stage = 'PREFLIGHT'
$logDir = Join-Path ([System.IO.Path]::GetTempPath()) ('crai-f2-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $logDir | Out-Null
$instance = 'CRAI_' + [guid]::NewGuid().ToString('N').Substring(0,12)
$database = 'CRAI_F2'
$created = $false
$server = $null
$configChanged = $false
$config = Join-Path $root 'Gestion de biblotecas vFinal/Web.config'
$originalConfig = $null
function Report([string]$key,[string]$value) {
    Write-Host ("CRAI_EVIDENCE {0}={1}" -f $key,$value)
}
function Exec-Checked([string]$program,[string[]]$arguments,[string]$logName) {
    $path = Join-Path $logDir $logName
    # Do not echo raw build output: public logs should contain only status and diagnostic codes.
    $old = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $program @arguments *> $path
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    if ($code -ne 0) {
        $codes = @(Select-String -Path $path -Pattern '(?i)\b(?:MSB|NU|CS|ASPNET)[0-9]{3,5}\b' -AllMatches | ForEach-Object { $_.Matches.Value } | Sort-Object -Unique)
        Report 'ERROR_CODES' ($codes -join ',')
        throw "Native command failed with exit code $code"
    }
}
function Sql-Exec([string]$connection,[string]$statement,[hashtable]$parameters=@{}) {
    $cn = New-Object System.Data.SqlClient.SqlConnection($connection)
    try {
        $cn.Open()
        $cmd = $cn.CreateCommand()
        $cmd.CommandText = $statement
        $cmd.CommandTimeout = 30
        foreach($key in $parameters.Keys) { [void]$cmd.Parameters.AddWithValue($key,$parameters[$key]) }
        [void]$cmd.ExecuteNonQuery()
    } finally { $cn.Dispose() }
}
function Sql-Scalar([string]$connection,[string]$statement) {
    $cn = New-Object System.Data.SqlClient.SqlConnection($connection)
    try { $cn.Open(); $cmd=$cn.CreateCommand(); $cmd.CommandText=$statement; return $cmd.ExecuteScalar() }
    finally { $cn.Dispose() }
}
function Get-Token([string]$html) {
    $match = [regex]::Match($html,'(?is)<input\b(?=[^>]*\bname="__RequestVerificationToken")(?=[^>]*\bvalue="([^"]+)")[^>]*>')
    if (-not $match.Success) { throw 'Login token not found' }
    return [System.Net.WebUtility]::HtmlDecode($match.Groups[1].Value)
}
try {
    if ($env:OS -ne 'Windows_NT') { throw 'Windows is required' }
    Report 'OS' ([System.Environment]::OSVersion.Version.ToString())
    Report 'SHA' ((git rev-parse HEAD).Trim())
    Report 'IMAGE' ([string]$env:ImageVersion)
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
    if (-not (Test-Path $vswhere)) { throw 'vswhere absent' }
    $vs = (& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -property installationPath | Select-Object -First 1)
    if (-not $vs) { throw 'MSBuild unavailable' }
    $msbuild = Join-Path $vs 'MSBuild/Current/Bin/MSBuild.exe'
    $nuget = (Get-Command nuget.exe -ErrorAction Stop).Source
    $pack = Join-Path ${env:ProgramFiles(x86)} 'Reference Assemblies/Microsoft/Framework/.NETFramework/v4.8/mscorlib.dll'
    if (-not (Test-Path $pack)) { throw 'Targeting pack 4.8 missing' }
    Report 'MSBUILD' ((Get-Item $msbuild).VersionInfo.FileVersion)
    Report 'NUGET' ((Get-Item $nuget).VersionInfo.FileVersion)
    $sln = Join-Path $root 'Gestion de biblotecas vFinal.sln'
    $stage = 'T01_RESTORE'
    Exec-Checked $nuget @('restore',$sln,'-NonInteractive','-Source','https://api.nuget.org/v3/index.json') 'restore.log'
    Report $stage 'PASS'
    $stage = 'T01_BUILD'
    Exec-Checked $msbuild @($sln,'/t:Build','/p:Configuration=Release','/m','/nologo','/v:minimal') 'build.log'
    $app = Join-Path $root 'Gestion de biblotecas vFinal'
    if (-not (Test-Path (Join-Path $app 'bin/Gestion de biblotecas vFinal.dll'))) { throw 'Web assembly missing' }
    Report $stage 'PASS'
    $stage = 'T02_SCHEMA'
    $localdb = Get-Command SqlLocalDB.exe -ErrorAction SilentlyContinue
    if ($localdb) { $dbExe = $localdb.Source } else {
        $dbExe = Get-ChildItem (Join-Path $env:ProgramFiles 'Microsoft SQL Server') -Filter SqlLocalDB.exe -Recurse -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    if (-not $dbExe) { throw 'LocalDB not installed' }
    Exec-Checked $dbExe @('create',$instance) 'localdb-create.log'
    $created = $true
    Exec-Checked $dbExe @('start',$instance) 'localdb-start.log'
    $masterConn = "Data Source=(localdb)\$instance;Initial Catalog=master;Integrated Security=True;Connect Timeout=15"
    $conn = "Data Source=(localdb)\$instance;Initial Catalog=$database;Integrated Security=True;Connect Timeout=15"
    Sql-Exec $masterConn "CREATE DATABASE [$database]"
    # Execute only the reviewed DDL batches, not the source database reset or demo data.
    $batches = [regex]::Split((Get-Content (Join-Path $root 'Libreria.sql') -Raw),'(?im)^\s*GO\s*$')
    $ddl = @($batches | Where-Object { $_ -match '(?im)^\s*CREATE\s+(?:TABLE|OR\s+ALTER\s+PROCEDURE)\s+' })
    if ($ddl.Count -ne 17) { throw 'Unexpected schema batch count; review baseline' }
    foreach ($batch in $ddl) { Sql-Exec $conn $batch }
    $tables = Sql-Scalar $conn "SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0"
    $procedures = Sql-Scalar $conn "SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped=0"
    if ($tables -ne 6 -or $procedures -ne 11) { throw 'Unexpected schema counts' }
    Report 'TABLES' ([string]$tables)
    Report 'PROCEDURES' ([string]$procedures)
    Report 'SQL_VERSION' ([string](Sql-Scalar $conn "SELECT CONVERT(varchar(30),SERVERPROPERTY('ProductVersion'))"))
    Report $stage 'PASS'
    $stage = 'FIXTURES'
    $pwd = [guid]::NewGuid().ToString('N')
    Sql-Exec $conn "INSERT INTO tb_rol (IdRol,Nombre) VALUES (1,'Administrador'); INSERT INTO tb_editorial (CodigoEditorial,Nombre,Pais) VALUES (1,'CRAI Fixture','PE'); INSERT INTO tb_libro (CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('F200001','CRAI F2 Fixture','F2-ISBN',1,10,4); INSERT INTO tb_usuario (NombreUsuario,Clave,IdRol) VALUES ('crai_fixture',@p,1);" @{'@p'=$pwd}
    Report $stage 'PASS'
    $stage = 'STARTUP'
    # Override the connection only in the disposable workspace; never use original credentials.
    $originalConfig = [IO.File]::ReadAllBytes($config)
    [xml]$settings = Get-Content $config -Raw
    $node = $settings.SelectSingleNode('/configuration/connectionStrings/add[@name="cadena"]')
    if (-not $node) { throw 'Expected connection setting absent' }
    $node.SetAttribute('connectionString',$conn)
    $settings.Save($config)
    $configChanged = $true
    $iis = Join-Path $env:ProgramFiles 'IIS Express/iisexpress.exe'
    if (-not (Test-Path $iis)) { $iis = Join-Path ${env:ProgramFiles(x86)} 'IIS Express/iisexpress.exe' }
    if (-not (Test-Path $iis)) { throw 'IIS Express unavailable' }
    $port = 54821
    $base = "http://localhost:$port"
    $server = Start-Process -FilePath $iis -ArgumentList @("/path:`"$app`"","/port:$port",'/systray:false') -PassThru -RedirectStandardOutput (Join-Path $logDir 'iis.out') -RedirectStandardError (Join-Path $logDir 'iis.err')
    $login = $null
    for($attempt=0;$attempt -lt 40;$attempt++) {
        try {
            $login = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable session -TimeoutSec 5
            if ($login.StatusCode -eq 200) { break }
        } catch { Start-Sleep -Seconds 2 }
    }
    if (-not $login -or $login.StatusCode -ne 200) { throw 'Login GET unavailable' }
    Report $stage 'PASS'
    $stage = 'T03_INVALID_LOGIN'
    $bad = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $session -Method Post -Body @{ Usuario='crai_fixture'; Password=[guid]::NewGuid().ToString('N'); __RequestVerificationToken=(Get-Token $login.Content) } -TimeoutSec 20
    if ($bad.StatusCode -ne 200 -or -not ($bad.Content -match '__RequestVerificationToken')) { throw 'Unexpected invalid login behavior' }
    if (@($session.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -ne 0) { throw 'Invalid login created session' }
    Report $stage 'PASS'
    $stage = 'T03_VALID_LOGIN'
    $good = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $session -Method Post -Body @{ Usuario='crai_fixture'; Password=$pwd; __RequestVerificationToken=(Get-Token $bad.Content) } -TimeoutSec 30
    if (@($session.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -eq 0) { throw 'Expected auth cookie absent' }
    Report $stage 'PASS'
    $stage = 'T08_CATALOG_READ'
    $catalog = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    if ($catalog.StatusCode -ne 200 -or $catalog.Content -notmatch 'CRAI F2 Fixture') { throw 'Synthetic book not shown' }
    Report $stage 'PASS'
    $stage = 'T11_SYNTHETIC_SALE'
    # Register a normal internal record only, against the isolated synthetic database.
    # No payment gateway, money movement, external API or real purchase is involved.
    $cart = Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $session -Method Post -Body @{ codigo='F200001'; titulo='CRAI F2 Fixture'; precio='10'; cantidad='1' } -TimeoutSec 20
    if ($cart.StatusCode -ne 200 -or $cart.Content -notmatch 'CRAI F2 Fixture') { throw 'Fixture not in cart' }
    $order = Invoke-WebRequest "$base/Venta/ProcesarVenta" -UseBasicParsing -WebSession $session -Method Post -Body @{ __RequestVerificationToken=(Get-Token $cart.Content) } -TimeoutSec 30
    if ($order.StatusCode -ne 200) { throw 'Synthetic sale response unexpected' }
    $headers = Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE Total=10"
    $details = Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle d INNER JOIN tb_venta_cabecera c ON c.IdVenta=d.IdVenta WHERE d.CodigoLibro='F200001' AND d.Cantidad=1 AND d.PrecioUnitario=10 AND c.Total=10"
    $stock = Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'"
    if ($headers -ne 1 -or $details -ne 1 -or $stock -ne 3) { throw 'Synthetic sale not consistent' }
    Report $stage 'PASS'
    Report 'RESULT' 'SMOKE_PASS'
} catch {
    # Log only stage and exception type, not raw bodies/connection strings.
    Report $stage 'FAIL_OR_BLOCKED'
    Report 'EXCEPTION_TYPE' $_.Exception.GetType().Name
    Report 'RESULT' 'NOT_PASS'
    exit 1
} finally {
    if ($server) { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue }
    if ($configChanged) { [IO.File]::WriteAllBytes($config,$originalConfig) }
    if ($created) {
        & $dbExe stop $instance -k *> $null
        & $dbExe delete $instance *> $null
    }
    Remove-Item $logDir -Recurse -Force -ErrorAction SilentlyContinue
}
