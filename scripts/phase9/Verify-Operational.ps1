# Only dot-sourced by the disposable regression after T22.
$stage='T23_PROCESS_REPLAY'
Sql-Exec $conn "INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('OPS0001','Operation fixture','OPS-ISBN',1,9,10)"
$op=[guid]::NewGuid().ToString()
$opsExe=Join-Path $harness 'OperationCheck.exe'
[IO.File]::WriteAllText($opsExe+'.config',$testConfig)
Exec-Checked $compiler @('/nologo','/target:exe',("/out:"+$opsExe),("/reference:"+(Join-Path $bin 'DAO_Implement.dll')),("/reference:"+(Join-Path $bin 'Dominio.Dominio.dll')),(Join-Path $root 'scripts/phase9/OperationCheck.cs')) 'operation-build.log'
$first=Start-Process -FilePath $opsExe -ArgumentList @($op,$abuseAId,1) -PassThru -NoNewWindow
$second=Start-Process -FilePath $opsExe -ArgumentList @($op,$abuseAId,1) -PassThru -NoNewWindow
try {
    if(-not $first.WaitForExit(45000) -or -not $second.WaitForExit(45000)){throw 'Process timeout'}
    if($first.ExitCode -ne 0 -or $second.ExitCode -ne 0){throw 'Concurrent retry failed'}
} finally {
    foreach($process in @($first,$second)){if(-not $process.HasExited){$process.Kill()};$process.Dispose()}
}
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE OperacionId='$op' AND IdUsuario=$abuseAId AND Total=9") -ne 1 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='OPS0001'") -ne 9){throw 'Cross process duplicate'}
Exec-Checked $opsExe @($op,[string]$abuseAId,'1') 'operation-replay.log'
if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='OPS0001'") -ne 9){throw 'Durable replay changed stock'}
Report $stage 'PASS'
$stage='T23_PAYLOAD_CONFLICT'
& $opsExe $op $abuseAId 2
if($LASTEXITCODE -ne 1 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='OPS0001'") -ne 9){throw 'Changed payload accepted'}
Report $stage 'PASS'
$stage='T23_OWNER_SCOPE'
Exec-Checked $opsExe @($op,[string]$abuseBId,'1') 'operation-other-owner.log'
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE OperacionId='$op'") -ne 2 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='OPS0001'") -ne 8){throw 'Owner scope failed'}
Report $stage 'PASS'
$stage='T23_STALE_REVISION'
$cat=Get-AbusePage $abuseA 'Libro/Index'
$basket=Post-Abuse $abuseA 'Venta/AgregarCarrito' @{codigo='OPS0001';cantidad='1'} (Get-Token $cat.Content)
$newOp=Get-Operation $basket.Content
# Old committed key must not consume the new revision.
$null=Post-Abuse $abuseA 'Venta/ProcesarVenta' @{operacionId=$checkoutOp} (Get-Token $basket.Content)
$still=Get-AbusePage $abuseA
if((Get-Operation $still.Content) -ne $newOp -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='OPS0001'") -ne 8){throw 'Replay consumed new basket'}
Expect-Status "$base/Venta/ProcesarVenta" $abuseA @{operacionId=[guid]::NewGuid().ToString();__RequestVerificationToken=(Get-Token $still.Content)} 409
Expect-Status "$base/Venta/ProcesarVenta" $abuseA @{__RequestVerificationToken=(Get-Token $still.Content)} 400
Expect-Status "$base/Venta/ProcesarVenta" $abuseA @{operacionId=(Get-Operation $abuseCartB.Content);__RequestVerificationToken=(Get-Token $still.Content)} 409
Report $stage 'PASS'
