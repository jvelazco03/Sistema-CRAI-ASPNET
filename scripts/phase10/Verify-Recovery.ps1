# Dot-sourced within F9's disposable dual-worker test, only on a GitHub-hosted runner.
$stage='T25_PREFLIGHT'
if($env:CRAI_PHASE10 -ne '1' -or $env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or $instance -notmatch '^CRAI_[a-f0-9]{12}$' -or $database -ne 'CRAI_F2' -or $base -ne 'http://localhost:54821' -or $otherBase -ne 'http://localhost:54822'){throw 'Isolated CI required'}
Report $stage 'PASS'
$stage='T25_LOGOUT_REPLAY'
# Replay independently copied cookies after logout, not just the cookie jar modified by logout.
$copied=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$copied.Cookies.Add([uri]$base,[Net.Cookie]::new('ASP.NET_SessionId',$logoutSid,'/'))
$copied.Cookies.Add([uri]$base,[Net.Cookie]::new('.ASPXAUTH',$logoutAuth,'/'))
$denied=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $copied -TimeoutSec 20
if($denied.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Logged-out cookie replay accepted'}
Report $stage 'PASS'
$stage='T25_SOAK'
Sql-Exec $conn "WITH n AS (SELECT TOP (2000) ROW_NUMBER() OVER(ORDER BY a.object_id,b.object_id) AS i FROM sys.all_objects a CROSS JOIN sys.all_objects b) INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) SELECT 'Q'+RIGHT('000000'+CONVERT(varchar(6),i),6),'CRAI Quality '+CONVERT(varchar(6),i),'Q-F10',1,10,3 FROM n"
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE ISBN='Q-F10'") -ne 2000){throw 'Soak fixture count mismatch'}
$beforeStock=Sql-Scalar $conn "SELECT SUM(CONVERT(bigint,Stock)) FROM tb_libro"
$beforeSales=Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera"
$env:CRAI_PLAYWRIGHT_DIR=Join-Path $logDir 'playwright/node_modules/playwright-core'
$env:CRAI_SOAK_PASSWORD=$secret
try {
    $soakLog=Join-Path $logDir 'soak.log'
    & (Get-Command node.exe -ErrorAction Stop).Source (Join-Path $root 'scripts/phase10/Verify-Soak.cjs') *> $soakLog
    $soakExit=$LASTEXITCODE
    Get-Content $soakLog | Where-Object {$_ -match '^CRAI_EVIDENCE T25_SOAK_[A-Z0-9_]+=(PASS|[0-9]+)$'} | ForEach-Object {Write-Host $_}
    if($soakExit -ne 0){throw 'Sustained load failed'}
} finally {Remove-Item Env:CRAI_PLAYWRIGHT_DIR,Env:CRAI_SOAK_PASSWORD -ErrorAction SilentlyContinue}
if((Sql-Scalar $conn "SELECT SUM(CONVERT(bigint,Stock)) FROM tb_libro") -ne $beforeStock -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera") -ne $beforeSales){throw 'Read-only load mutated database'}
Report 'T25_SOAK_INTEGRITY' 'PASS'
$stage='T25_WORKER_FAILOVER'
$page=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable recovery -TimeoutSec 20
$loginReply=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $recovery -Method Post -Body @{Usuario='crai_multi';Password=$secret;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 30
if($loginReply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Failover login failed'}
$cart=Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $recovery -Method Post -Body @{codigo='MWK0001';cantidad='1';__RequestVerificationToken=(Get-Token $loginReply.Content)} -TimeoutSec 30
$op=Get-Operation $cart.Content
$oldPid=$worker1.Id
$clock=[Diagnostics.Stopwatch]::StartNew()
Stop-Process -Id $oldPid -Force
if(-not $worker1.WaitForExit(10000)){throw 'Worker did not stop'}
$surviving=Invoke-WebRequest "$otherBase/Venta/VerCarrito" -UseBasicParsing -WebSession $recovery -TimeoutSec 20
if($surviving.Content -notmatch 'MWK0001' -or (Get-Operation $surviving.Content) -ne $op){throw 'Cart lost after process failure'}
$null=Invoke-WebRequest "$otherBase/Venta/ProcesarVenta" -UseBasicParsing -WebSession $recovery -Method Post -Body @{operacionId=$op;__RequestVerificationToken=(Get-Token $surviving.Content)} -TimeoutSec 30
$clock.Stop()
Report 'T25_WORKER_CONTINUITY_MS' ([string]$clock.ElapsedMilliseconds)
if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='MWK0001'") -ne 1){throw 'Checkout after failover not committed'}
Report $stage 'PASS'
$stage='T25_WORKER_RESTART'
$clock=[Diagnostics.Stopwatch]::StartNew()
$worker1=Start-Process -FilePath $iis -ArgumentList @("/path:`"$app`"","/port:54821",'/systray:false') -PassThru -RedirectStandardOutput (Join-Path $logDir 'worker-restart.out') -RedirectStandardError (Join-Path $logDir 'worker-restart.err')
$ready=$false
for($i=0;$i -lt 30;$i++){try{$reply=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $recovery -TimeoutSec 5;if($reply.BaseResponse.ResponseUri.AbsolutePath -match '/Libro'){$ready=$true;break}}catch{};Start-Sleep -Seconds 1}
if(-not $ready -or $worker1.HasExited -or $worker1.Id -eq $oldPid){throw 'Restart did not recover shared session'}
$clock.Stop();Report 'T25_WORKER_RESTART_MS' ([string]$clock.ElapsedMilliseconds)
$null=Invoke-WebRequest "$base/Venta/ProcesarVenta" -UseBasicParsing -WebSession $recovery -Method Post -Body @{operacionId=$op;__RequestVerificationToken=(Get-Token $reply.Content)} -TimeoutSec 30
if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='MWK0001'") -ne 1 -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_cabecera WHERE OperacionId='$op'") -ne 1){throw 'Replay after restart duplicated sale'}
Report $stage 'PASS'
$stage='T25_ORIGIN_LIMIT'
# Reset only the isolated test counters; no production data or configuration.
Sql-Exec $conn 'DELETE FROM dbo.CraiAuthBucket'
for($i=0;$i -lt 40;$i++){
    $url=if($i%2 -eq 0){$base}else{$otherBase}
    $page=Invoke-WebRequest "$url/Usuario/Login" -UseBasicParsing -SessionVariable originTest -TimeoutSec 20
    $r=Invoke-WebRequest "$url/Usuario/Login" -UseBasicParsing -WebSession $originTest -Method Post -Body @{Usuario=('synthetic_missing_'+$i);Password=$wrong;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 20
    if($r.StatusCode -ne 200 -or $r.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Unexpected origin fixture response'}
}
$page=Invoke-WebRequest "$otherBase/Usuario/Login" -UseBasicParsing -SessionVariable originTest -TimeoutSec 20
Expect-Status "$otherBase/Usuario/Login" $originTest @{Usuario='crai_multi';Password=$secret;__RequestVerificationToken=(Get-Token $page.Content)} 429
Report $stage 'PASS'
