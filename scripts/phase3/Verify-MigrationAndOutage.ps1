# Requires the existing disposable LocalDB instance and completed logout.
$stage='T15_DB_FAILURE'
[xml]$outageSettings=Get-Content $config -Raw
$node=$outageSettings.SelectSingleNode('/configuration/connectionStrings/add[@name="cadena"]')
$node.SetAttribute('connectionString',($conn.Replace("Initial Catalog=$database","Initial Catalog=CRAI_MISSING")))
$outageSettings.Save($config)
try{
    Start-Sleep -Seconds 3
    $page=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable failSession -TimeoutSec 30
    $response=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $failSession -Method Post -Body @{Usuario='crai_fixture';Password=$pwd;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 30
    if ($response.Content -notmatch 'No se pudo iniciar' -or $response.Content.Contains($pwd) -or $response.Content -match 'CRAI_MISSING|SqlException|ConnectionString'){throw 'Database failure not controlled'}
    if (@($failSession.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'Authentication on unavailable DB'}
}finally{$node.SetAttribute('connectionString',$conn);$outageSettings.Save($config)}
Start-Sleep -Seconds 3
$page=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable recoverSession -TimeoutSec 30
$response=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $recoverSession -Method Post -Body @{Usuario='crai_fixture';Password=$pwd;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 30
if (@($recoverSession.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -eq 0){throw 'Recovery unsuccessful'}
Report $stage 'PASS'

$stage='T02_MIGRATION_LEGACY'
$migrationDb='CRAI_MIGRATION_TEST'
$migrationConn=$conn.Replace("Initial Catalog=$database","Initial Catalog=$migrationDb")
Sql-Exec $masterConn "CREATE DATABASE [$migrationDb]"
$legacy=(& git show '300b64ecf422a545f5172c21af33802fe1b3ef52:Libreria.sql') -join [Environment]::NewLine
if($LASTEXITCODE -ne 0){throw 'Legacy schema unavailable'}
$ddl=@([regex]::Split($legacy,'(?im)^\s*GO\s*$') | Where-Object {$_ -match '(?im)^\s*CREATE\s+(?:TABLE|OR\s+ALTER\s+PROCEDURE)\s+'})
if($ddl.Count -ne 17){throw 'Legacy DDL count mismatch'}
foreach($batch in $ddl){Sql-Exec $migrationConn $batch}
$legacyPassword=[guid]::NewGuid().ToString('N')
Sql-Exec $migrationConn "INSERT INTO tb_rol(IdRol,Nombre) VALUES (1,'Admin'); INSERT INTO tb_usuario(NombreUsuario,Clave,IdRol) VALUES ('migration_fixture',@p,1); INSERT INTO tb_editorial(CodigoEditorial,Nombre,Pais) VALUES (1,'Migration Press','PE'); INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('MIG0001','Migration book','MIG-ISBN',1,10,-1); INSERT INTO tb_venta_cabecera(IdUsuario,Total) SELECT IdUsuario,10 FROM tb_usuario WHERE NombreUsuario='migration_fixture'; INSERT INTO tb_venta_detalle(IdVenta,CodigoLibro,Cantidad,PrecioUnitario) SELECT IdVenta,'MIG0001',1,10 FROM tb_venta_cabecera" @{'@p'=$legacyPassword}
$upgrade=Get-Content (Join-Path $root 'scripts/phase3/Upgrade-Schema.sql') -Raw
$rejected=$false
try{Sql-Exec $migrationConn $upgrade}catch [System.Data.SqlClient.SqlException]{if($_.Exception.Number -ne 50001){throw};$rejected=$true}
if(-not $rejected -or (Sql-Scalar $migrationConn "SELECT COUNT(*) FROM sys.check_constraints WHERE name LIKE 'CK_CRAI_%'") -ne 0 -or (Sql-Scalar $migrationConn "SELECT Clave FROM tb_usuario WHERE NombreUsuario='migration_fixture'") -ne $legacyPassword){throw 'Invalid migration did not preserve legacy state'}
Report 'T02_MIGRATION_REJECT_INVALID' 'PASS'
Sql-Exec $migrationConn "UPDATE tb_libro SET Stock=2 WHERE CodigoLibro='MIG0001'"
Sql-Exec $migrationConn $upgrade
if((Sql-Scalar $migrationConn "SELECT COUNT(*) FROM sys.check_constraints WHERE name LIKE 'CK_CRAI_%' AND is_not_trusted=0") -ne 5 -or (Sql-Scalar $migrationConn "SELECT Clave FROM tb_usuario WHERE NombreUsuario='migration_fixture'") -ne 'RESET_REQUIRED' -or (Sql-Scalar $migrationConn "SELECT COUNT(*) FROM tb_venta_detalle WHERE CodigoLibro='MIG0001' AND Cantidad=1 AND PrecioUnitario=10") -ne 1 -or (Sql-Scalar $migrationConn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='MIG0001' AND Stock=2 AND Precio=10") -ne 1){throw 'Migration data invariants failed'}
$rejected=$false
try{Sql-Exec $migrationConn "UPDATE tb_libro SET Stock=-1 WHERE CodigoLibro='MIG0001'"}catch [System.Data.SqlClient.SqlException]{if($_.Exception.Number -ne 547){throw};$rejected=$true}
if(-not $rejected){throw 'Migrated constraint not enforced'}
Report $stage 'PASS'
$stage='T23_MIGRATION'
$ops=Get-Content (Join-Path $root 'scripts/phase9/Upgrade-Operational.sql') -Raw
Sql-Exec $migrationConn $ops
Sql-Exec $migrationConn $ops
if((Sql-Scalar $migrationConn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE OperacionId IS NULL AND OperacionHuella IS NULL") -ne 1){throw 'Legacy reservation was changed'}
Report $stage 'PASS'
Sql-Exec $migrationConn $authUpgrade
Sql-Exec $migrationConn $authUpgrade
$stage='T03_MIGRATION_RESET'
$node.SetAttribute('connectionString',$migrationConn);$outageSettings.Save($config)
try{
    Start-Sleep -Seconds 3
    $page=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable migSession -TimeoutSec 30
    $response=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $migSession -Method Post -Body @{Usuario='migration_fixture';Password=$legacyPassword;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 30
    if(@($migSession.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'Legacy login remained authorized'}
    $newPassword=[guid]::NewGuid().ToString('N')
    Sql-Exec $migrationConn "UPDATE tb_usuario SET Clave=@p WHERE NombreUsuario='migration_fixture'" @{'@p'=(New-PasswordHash $newPassword)}
    $response=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $migSession -Method Post -Body @{Usuario='migration_fixture';Password=$newPassword;__RequestVerificationToken=(Get-Token $response.Content)} -TimeoutSec 30
    if(@($migSession.Cookies.GetCookies([uri]$base) | Where-Object Name -eq '.ASPXAUTH').Count -eq 0){throw 'Reset account not authorized'}
}finally{$node.SetAttribute('connectionString',$conn);$outageSettings.Save($config)}
Report $stage 'PASS'
