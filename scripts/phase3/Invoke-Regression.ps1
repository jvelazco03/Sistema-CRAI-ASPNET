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
function Expect-Status([string]$uri,$session,[hashtable]$body,[int]$expected) {
    $code = 0
    try { $reply=Invoke-WebRequest $uri -UseBasicParsing -WebSession $session -Method Post -Body $body -TimeoutSec 20; $code=[int]$reply.StatusCode }
    catch { if ($_.Exception.Response) { $code=[int]$_.Exception.Response.StatusCode } else { throw } }
    if ($code -ne $expected) { throw "Unexpected response status" }
}
function Get-Token([string]$html) {
    $match = [regex]::Match($html,'(?is)<input\b(?=[^>]*\bname="__RequestVerificationToken")(?=[^>]*\bvalue="([^"]+)")[^>]*>')
    if (-not $match.Success) { throw 'Login token not found' }
    return [System.Net.WebUtility]::HtmlDecode($match.Groups[1].Value)
}
function Get-Operation([string]$html) {
    $match = [regex]::Match($html,'(?is)<input\b(?=[^>]*\bname="operacionId")(?=[^>]*\bvalue="([^"]+)")[^>]*>')
    if (-not $match.Success) { throw 'Operation token not found' }
    return ([guid]$match.Groups[1].Value).ToString()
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
    $stage = 'T02_LOCALDB_START'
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
    $stage = 'T01_RESTORE'
    Exec-Checked $nuget @('restore',$sln,'-NonInteractive','-Source','https://api.nuget.org/v3/index.json') 'restore.log'
    Report $stage 'PASS'
    $stage = 'T01_BUILD'
    Exec-Checked $msbuild @($sln,'/t:Build','/p:Configuration=Release','/m','/nologo','/v:minimal') 'build.log'
    $app = Join-Path $root 'Gestion de biblotecas vFinal'
    if (-not (Test-Path (Join-Path $app 'bin/Gestion de biblotecas vFinal.dll'))) { throw 'Web assembly missing' }
    Report $stage 'PASS'
    $stage = 'T18_RULES_HARNESS'
    $ruleDir = Join-Path $logDir 'rules-harness'
    New-Item -ItemType Directory -Path $ruleDir | Out-Null
    $ruleBin = Join-Path $app 'bin'
    Copy-Item (Join-Path $ruleBin '*.dll') -Destination $ruleDir
    $ruleExe = Join-Path $ruleDir 'RulesCheck.exe'
    $ruleCompiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    Exec-Checked $ruleCompiler @('/nologo','/target:exe',("/out:"+$ruleExe),("/reference:"+(Join-Path $ruleDir 'Dominio.Dominio.dll')),("/reference:"+(Join-Path $ruleDir 'Gestion de biblotecas vFinal.dll')),(Join-Path $root 'scripts/phase4/RulesCheck.cs')) 'rules-build.log'
    Exec-Checked $ruleExe @() 'rules.log'
    $ruleMarkers = @(Get-Content (Join-Path $logDir 'rules.log') | Where-Object { $_ -match '^CRAI_EVIDENCE (?:T18_(DOMAIN_RULES|THROTTLE_CLOCK_ORIGIN|FLASH_DATA)|T19_THROTTLE_CAPACITY_CONCURRENCY)=PASS$' })
    if ($ruleMarkers.Count -ne 4) { throw 'Missing rule evidence' }
    $ruleMarkers | ForEach-Object { Write-Host $_ }
    Report $stage 'PASS'
    $stage = 'T02_LOCALDB_READY'
    $ready = $false
    $deadline=[DateTime]::UtcNow.AddMinutes(6)
    $attempt=0
    while ([DateTime]::UtcNow -lt $deadline) {
        $attempt++
        try {
            $info = (& $dbExe info $instance) -join [Environment]::NewLine
            $pipe = [regex]::Match($info,'(?i)np:\\\\.\\pipe\\[^\r\n]+')
            if ($pipe.Success) {
                $source=$pipe.Value.Trim()
                $masterConn="Data Source=$source;Initial Catalog=master;Integrated Security=True;Connect Timeout=5"
                $conn="Data Source=$source;Initial Catalog=$database;Integrated Security=True;Connect Timeout=15"
            }
            if ((Sql-Scalar $masterConn 'SELECT 1') -eq 1) { $ready=$true; break }
        }
        catch {
            if ($_.Exception -is [System.Data.SqlClient.SqlException] -and ($attempt -eq 1 -or ($attempt % 10) -eq 0)) {
                Report 'LOCALDB_SQL_ERROR_NUMBER' ([string]$_.Exception.Number)
            }
            Start-Sleep -Seconds 5
        }
    }
    Report 'LOCALDB_ATTEMPTS' ([string]$attempt)
    if (-not $ready) { throw 'Isolated LocalDB readiness check failed' }
    Report $stage 'PASS'
    $stage = 'T02_SCHEMA'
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
    $stage = 'T23_SCHEMA'
    $operational = Get-Content (Join-Path $root 'scripts/phase9/Upgrade-Operational.sql') -Raw
    Sql-Exec $conn $operational
    Sql-Exec $conn $operational
    if ((Sql-Scalar $conn "SELECT COUNT(*) FROM sys.indexes WHERE name='UX_CRAI_Operacion' AND is_unique=1 AND has_filter=1") -ne 1) { throw 'Missing operation index' }
    Report $stage 'PASS'
    $stage = 'T24_AUTH_SCHEMA'
    $authUpgrade=Get-Content (Join-Path $root 'scripts/phase9/Upgrade-Authentication.sql') -Raw
    Sql-Exec $conn $authUpgrade
    Sql-Exec $conn $authUpgrade
    if((Sql-Scalar $conn "SELECT COUNT(*) FROM sys.tables WHERE name IN ('CraiAuthBucket','CraiLoginGrant')") -ne 2){throw 'Auth schema missing'}
    Report $stage 'PASS'
    $stage = 'FIXTURES'
    $pwd = [guid]::NewGuid().ToString('N')
    function New-PasswordHash([string]$value) {
        $salt = New-Object byte[] 16
        $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        $rng.GetBytes($salt); $rng.Dispose()
        $derive = [System.Security.Cryptography.Rfc2898DeriveBytes]::new($value,$salt,600000,[System.Security.Cryptography.HashAlgorithmName]::SHA256)
        try { return ('pbkdf2-sha256$600000$' + [Convert]::ToBase64String($salt) + '$' + [Convert]::ToBase64String($derive.GetBytes(32))) }
        finally { $derive.Dispose() }
    }
    $hash = New-PasswordHash $pwd
    $readerHash = New-PasswordHash $pwd
    Sql-Exec $conn "INSERT INTO tb_rol (IdRol,Nombre) VALUES (1,'Admin'),(2,'Alumno'); INSERT INTO tb_editorial (CodigoEditorial,Nombre,Pais) VALUES (1,'CRAI Fixture','PE'); INSERT INTO tb_libro (CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('F200001','CRAI F2 Fixture','F2-ISBN',1,10,4),('F200002','CRAI F3 Fixture','F3-ISBN',1,15,2); INSERT INTO tb_usuario (NombreUsuario,Clave,IdRol) VALUES ('crai_fixture',@p,1),('crai_reader',@r,2),('crai_legacy','RESET_REQUIRED',2);" @{'@p'=$hash;'@r'=$readerHash}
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
    $badPassword = [guid]::NewGuid().ToString('N')
    $bad = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $session -Method Post -Body @{ Usuario='crai_fixture'; Password=$badPassword; __RequestVerificationToken=(Get-Token $login.Content) } -TimeoutSec 20
    if ($bad.StatusCode -ne 200 -or -not ($bad.Content -match '__RequestVerificationToken')) { throw 'Unexpected invalid login behavior' }
    if (@($session.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -ne 0) { throw 'Invalid login created session' }
    if ($bad.Content.Contains($badPassword) -or $bad.Content -match 'Error Crítico') { throw 'Unsafe login response' }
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
    $cart = Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $session -Method Post -Body @{ codigo='F200001'; titulo='CRAI F2 Fixture'; precio='1'; cantidad='1'; __RequestVerificationToken=(Get-Token $catalog.Content) } -TimeoutSec 20
    if ($cart.StatusCode -ne 200 -or $cart.Content -notmatch 'CRAI F2 Fixture') { throw 'Fixture not in cart' }
    $order = Invoke-WebRequest "$base/Venta/ProcesarVenta" -UseBasicParsing -WebSession $session -Method Post -Body @{ __RequestVerificationToken=(Get-Token $cart.Content); operacionId=(Get-Operation $cart.Content) } -TimeoutSec 30
    if ($order.StatusCode -ne 200) { throw 'Synthetic sale response unexpected' }
    $stage = 'T18_FLASH_RENDER'
    if ($order.Content -notmatch 'Venta registrada con' -or $order.Content -notmatch 'alert alert-success' -or $order.Content -match 'sweetalert2|Swal\.fire') { throw 'Expected encoded local flash message' }
    Report $stage 'PASS'
    $stage = 'T11_SYNTHETIC_SALE'
    $headers = Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE Total=10"
    $details = Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle d INNER JOIN tb_venta_cabecera c ON c.IdVenta=d.IdVenta WHERE d.CodigoLibro='F200001' AND d.Cantidad=1 AND d.PrecioUnitario=10 AND c.Total=10"
    $stock = Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'"
    if ($headers -ne 1 -or $details -ne 1 -or $stock -ne 3) { throw 'Synthetic sale not consistent' }
    Report $stage 'PASS'
    $stage = 'T04_ANONYMOUS'
    $anon = Invoke-WebRequest "$base/Editorial/Index" -UseBasicParsing -TimeoutSec 20
    if ($anon.Content -notmatch '__RequestVerificationToken' -or $anon.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login') { throw 'Anonymous access was not redirected' }
    Report $stage 'PASS'
    $stage = 'T05_ROLE'
    $readerLogin = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable readerSession -TimeoutSec 20
    $reader = Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $readerSession -Method Post -Body @{Usuario='crai_reader';Password=$pwd;__RequestVerificationToken=(Get-Token $readerLogin.Content)} -TimeoutSec 30
    $denied = Invoke-WebRequest "$base/Libro/Importar" -UseBasicParsing -WebSession $readerSession -TimeoutSec 20
    if ($denied.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login') { throw 'Restricted role unexpectedly permitted' }
    Report $stage 'PASS'
    $stage = 'T06_CSRF'
    Expect-Status "$base/Venta/AgregarCarrito" $session @{codigo='F200001';cantidad='1'} 400
    Report $stage 'PASS'
    $stage = 'T12_VALIDATION'
    $catalog = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    Expect-Status "$base/Venta/AgregarCarrito" $session @{codigo='F200001';cantidad='0';__RequestVerificationToken=(Get-Token $catalog.Content)} 400
    Expect-Status "$base/Venta/AgregarCarrito" $session @{codigo='F200001';cantidad='-1';__RequestVerificationToken=(Get-Token $catalog.Content)} 400
    Expect-Status "$base/Venta/AgregarCarrito" $session @{codigo='F200001';cantidad='999';__RequestVerificationToken=(Get-Token $catalog.Content)} 400
    if ((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'") -ne 3) { throw 'Stock changed unexpectedly' }
    Report $stage 'PASS'
    $stage = 'T14_ROLLBACK'
    # Prepare a two-item cart, then simulate another inventory update in this disposable DB.
    $catalog = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    $cartA = Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $session -Method Post -Body @{codigo='F200001';cantidad='1';__RequestVerificationToken=(Get-Token $catalog.Content)} -TimeoutSec 20
    $cartB = Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $session -Method Post -Body @{codigo='F200002';cantidad='1';__RequestVerificationToken=(Get-Token $cartA.Content)} -TimeoutSec 20
    Sql-Exec $conn "UPDATE tb_libro SET Stock=0 WHERE CodigoLibro='F200002'"
    $failedSale = Invoke-WebRequest "$base/Venta/ProcesarVenta" -UseBasicParsing -WebSession $session -Method Post -Body @{__RequestVerificationToken=(Get-Token $cartB.Content);operacionId=(Get-Operation $cartB.Content)} -TimeoutSec 30
    if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera") -ne 1 -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle") -ne 1 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'") -ne 3) { throw 'Rollback check failed' }
    Report $stage 'PASS'
    $catalog = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    $stage = 'T10_EXPORT'
    $export = Invoke-WebRequest "$base/Libro/Exportar" -UseBasicParsing -WebSession $session -TimeoutSec 30
    if ($export.StatusCode -ne 200 -or [string]$export.Headers['Content-Type'] -notmatch 'spreadsheetml') { throw 'Authorized export failed' }
    $readerExport = Invoke-WebRequest "$base/Libro/Exportar" -UseBasicParsing -WebSession $readerSession -TimeoutSec 20
    if ($readerExport.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login') { throw 'Unauthorized export allowed' }
    Report $stage 'PASS'
    $stage = 'T13_CONCURRENCY_DAO'
    Sql-Exec $conn "UPDATE tb_libro SET Stock=1 WHERE CodigoLibro='F200002'"
    # Compile a disposable executable that uses the built DAO and same isolated database.
    $bin = Join-Path $app 'bin'
    $testSource = Join-Path $root 'scripts/phase3/ConcurrentSaleCheck.cs'
    $harness = Join-Path $logDir 'dao-harness'
    New-Item -ItemType Directory -Path $harness | Out-Null
    Copy-Item (Join-Path $bin 'DAO_Implement.dll'),(Join-Path $bin 'Dominio.Dominio.dll'),(Join-Path $bin 'Dominio.Repositorio.dll') -Destination $harness
    $exe = Join-Path $harness 'CraiConcurrentSaleCheck.exe'
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    if (-not (Test-Path $compiler)) { throw 'Framework compiler unavailable' }
    $testConfig = '<?xml version="1.0"?><configuration><connectionStrings><add name="cadena" connectionString="' + [System.Security.SecurityElement]::Escape($conn) + '" /></connectionStrings></configuration>'
    [IO.File]::WriteAllText($exe+'.config',$testConfig)
    Exec-Checked $compiler @('/nologo','/target:exe',("/out:"+$exe),("/reference:"+(Join-Path $bin 'DAO_Implement.dll')),("/reference:"+(Join-Path $bin 'Dominio.Dominio.dll')),$testSource) 'concurrency-build.log'
    Exec-Checked $exe @() 'concurrency.log'
    if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera") -ne 2 -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle WHERE CodigoLibro='F200002'") -ne 1 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200002'") -ne 0) { throw 'Concurrency invariant failed' }
    Report $stage 'PASS'
    $extendedPassed=$true
    try { . (Join-Path $PSScriptRoot 'Verify-Extended.ps1') }
    catch { Report $stage 'FAIL_OR_BLOCKED'; Report 'EXCEPTION_TYPE' $_.Exception.GetType().Name; $extendedPassed=$false }
    try { . (Join-Path $PSScriptRoot 'Verify-AuthorizationAndConcurrency.ps1') }
    catch { Report $stage 'FAIL_OR_BLOCKED'; Report 'EXCEPTION_TYPE' $_.Exception.GetType().Name; $extendedPassed=$false }
    foreach($check in @('Verify-ExcelHardening.ps1','Verify-Browser.ps1','Verify-AccountHardening.ps1')){
        if($check -eq 'Verify-AccountHardening.ps1'){Sql-Exec $conn 'DELETE FROM dbo.CraiAuthBucket'}
        try { . (Join-Path $PSScriptRoot $check) }
        catch { Report $stage 'FAIL_OR_BLOCKED'; Report 'EXCEPTION_TYPE' $_.Exception.GetType().Name; $extendedPassed=$false }
    }
    $catalog = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    $stage = 'T07_LOGOUT'
    $loggedOut = Invoke-WebRequest "$base/Usuario/Salir" -UseBasicParsing -WebSession $session -Method Post -Body @{__RequestVerificationToken=(Get-Token $catalog.Content)} -TimeoutSec 20
    if (@($session.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -ne 0) { throw 'Auth cookie remained' }
    $closed = Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
    if ($closed.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login') { throw 'Session remained authorized' }
    Report $stage 'PASS'
    . (Join-Path $PSScriptRoot 'Verify-MigrationAndOutage.ps1')
    if (-not $extendedPassed) { throw 'Extended checks did not all pass' }
    # Fresh synthetic abuse window; never reset counters in the application.
    Sql-Exec $conn 'DELETE FROM dbo.CraiAuthBucket'
    . (Join-Path $PSScriptRoot '../phase8/Verify-Abuse.ps1')
    . (Join-Path $PSScriptRoot '../phase9/Verify-Operational.ps1')
    . (Join-Path $PSScriptRoot '../phase9/Verify-DistributedAuth.ps1')
    Report 'RESULT' 'REGRESSION_PASS'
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
