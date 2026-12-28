
# This script is dot-sourced only in the disposable Windows runner. No service is exposed.
$stage='T24_ROTATION'
$login=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable rotation -TimeoutSec 20
$oldSid=$rotation.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId']
if($null -eq $oldSid){throw 'Anonymous session not issued'}
$oldValue=$oldSid.Value
$loginReply=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $rotation -Method Post -Body @{Usuario='crai_fixture';Password=$pwd;__RequestVerificationToken=(Get-Token $login.Content)} -TimeoutSec 30
$newSid=$rotation.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId']
$auth=$rotation.Cookies.GetCookies([uri]$base)['.ASPXAUTH']
if($null -eq $newSid -or $null -eq $auth -or $newSid.Value -eq $oldValue -or $loginReply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Session ID did not rotate'}
$fixed=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$fixed.Cookies.Add([uri]$base,[Net.Cookie]::new('ASP.NET_SessionId',$oldValue,'/'))
$fixed.Cookies.Add([uri]$base,[Net.Cookie]::new('.ASPXAUTH',$auth.Value,'/'))
$blocked=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $fixed -TimeoutSec 20
if($blocked.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Old ID accepted'}
Expect-Status "$base/Venta/AgregarCarrito" $rotation @{codigo='OPS0001';cantidad='1';__RequestVerificationToken=(Get-Token $login.Content)} 400
Report $stage 'PASS'

$stage='T24_STATE_SERVICE'
# Explicitly allow only the synthetic GitHub-hosted or local disposable regression DB.
if($database -ne 'CRAI_F2' -or $instance -notmatch '^CRAI_[a-f0-9]{12}$'){throw 'Disposable fixture required'}
$state=Get-Service aspnet_state -ErrorAction SilentlyContinue
if($null -eq $state){throw 'ASP.NET State Service not installed'}
$wasRunning=$state.Status -eq 'Running'
$worker2=$null
$worker1=$null
try{
    if(-not $wasRunning){Start-Service aspnet_state}
    if($server -and -not $server.HasExited){Stop-Process -Id $server.Id -Force; $server.WaitForExit()}
    [xml]$distributed=Get-Content $config -Raw
    $sessionNode=$distributed.SelectSingleNode('/configuration/system.web/sessionState')
    $sessionNode.SetAttribute('mode','StateServer')
    $sessionNode.SetAttribute('stateConnectionString','tcpip=127.0.0.1:42424')
    $webNode=$distributed.SelectSingleNode('/configuration/system.web')
    $mk=$distributed.SelectSingleNode('/configuration/system.web/machineKey')
    if($null -eq $mk){$mk=$distributed.CreateElement('machineKey');[void]$webNode.AppendChild($mk)}
    function New-TestKey([int]$size){
        $key=New-Object byte[] $size
        $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
        try{$rng.GetBytes($key)}finally{$rng.Dispose()}
        return ([BitConverter]::ToString($key)).Replace('-','')
    }
    $mk.SetAttribute('validationKey',(New-TestKey 64))
    $mk.SetAttribute('decryptionKey',(New-TestKey 32))
    $mk.SetAttribute('validation','HMACSHA256')
    $mk.SetAttribute('decryption','AES')
    $distributed.Save($config)
    Sql-Exec $conn 'DELETE FROM dbo.CraiAuthBucket'
    $secret=[guid]::NewGuid().ToString('N')
    Sql-Exec $conn "INSERT INTO tb_usuario(NombreUsuario,Clave,IdRol) VALUES('crai_multi',@p,2),('crai_multi_limit',@p,2); INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES('MWK0001','Multiworker fixture','MWK-ISBN',1,8,3)" @{'@p'=(New-PasswordHash $secret)}
    $worker1=Start-Process -FilePath $iis -ArgumentList @("/path:`"$app`"","/port:54821",'/systray:false') -PassThru -RedirectStandardOutput (Join-Path $logDir 'worker-a.out') -RedirectStandardError (Join-Path $logDir 'worker-a.err')
    $worker2=Start-Process -FilePath $iis -ArgumentList @("/path:`"$app`"","/port:54822",'/systray:false') -PassThru -RedirectStandardOutput (Join-Path $logDir 'worker-b.out') -RedirectStandardError (Join-Path $logDir 'worker-b.err')
    $otherBase='http://localhost:54822'
    foreach($url in @($base,$otherBase)){
        $ready=$false
        for($i=0;$i -lt 30;$i++){
            try{$response=Invoke-WebRequest "$url/Usuario/Login" -UseBasicParsing -TimeoutSec 5; if($response.StatusCode -eq 200){$ready=$true;break}}catch{}
            Start-Sleep -Seconds 1
        }
        if(-not $ready){throw 'IIS worker unavailable'}
    }
    if($worker1.HasExited -or $worker2.HasExited -or $worker1.Id -eq $worker2.Id){throw 'Two IIS processes required'}
    Report $stage 'PASS'
    $stage='T24_CROSS_WORKER_SESSION'
    $firstPage=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable multi -TimeoutSec 20
    $loginReply=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $multi -Method Post -Body @{Usuario='crai_multi';Password=$secret;__RequestVerificationToken=(Get-Token $firstPage.Content)} -TimeoutSec 30
    if($loginReply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Worker A login failed'}
    $cross=Invoke-WebRequest "$otherBase/Libro/Index" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    if($cross.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Worker B did not share session'}
    $cart=Invoke-WebRequest "$otherBase/Venta/AgregarCarrito" -UseBasicParsing -WebSession $multi -Method Post -Body @{codigo='MWK0001';cantidad='1';__RequestVerificationToken=(Get-Token $cross.Content)} -TimeoutSec 30
    $sameCart=Invoke-WebRequest "$base/Venta/VerCarrito" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    if($sameCart.Content -notmatch 'MWK0001' -or (Get-Operation $cart.Content) -ne (Get-Operation $sameCart.Content)){throw 'Basket did not cross workers'}
    $null=Invoke-WebRequest "$base/Venta/ProcesarVenta" -UseBasicParsing -WebSession $multi -Method Post -Body @{operacionId=(Get-Operation $cart.Content);__RequestVerificationToken=(Get-Token $cart.Content)} -TimeoutSec 30
    if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='MWK0001'") -ne 2){throw 'Cross-worker checkout failed'}
    Report $stage 'PASS'
    $stage='T24_CROSS_WORKER_THROTTLE'
    $wrong=[guid]::NewGuid().ToString('N')
    for($i=0;$i -lt 5;$i++){
        $url=if($i%2 -eq 0){$base}else{$otherBase}
        $page=Invoke-WebRequest "$url/Usuario/Login" -UseBasicParsing -SessionVariable limited -TimeoutSec 20
        $result=Invoke-WebRequest "$url/Usuario/Login" -UseBasicParsing -WebSession $limited -Method Post -Body @{Usuario='crai_multi_limit';Password=$wrong;__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 30
        if($result.StatusCode -ne 200 -or $result.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Bad authentication accepted'}
    }
    $page=Invoke-WebRequest "$otherBase/Usuario/Login" -UseBasicParsing -SessionVariable limited -TimeoutSec 20
    Expect-Status "$otherBase/Usuario/Login" $limited @{Usuario=' CRAI_MULTI_LIMIT ';Password=$secret;__RequestVerificationToken=(Get-Token $page.Content)} 429
    Report $stage 'PASS'
    $stage='T24_CROSS_WORKER_LOGOUT'
    $page=Invoke-WebRequest "$otherBase/Libro/Index" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    $null=Invoke-WebRequest "$otherBase/Usuario/Salir" -UseBasicParsing -WebSession $multi -Method Post -Body @{__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 20
    $closed=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    if($closed.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Logout did not revoke shared state'}
    Report $stage 'PASS'
}finally{
    foreach($worker in @($worker1,$worker2)){if($null -ne $worker -and -not $worker.HasExited){Stop-Process -Id $worker.Id -Force -ErrorAction SilentlyContinue}}
    if(-not $wasRunning){Stop-Service aspnet_state -ErrorAction SilentlyContinue}
}
