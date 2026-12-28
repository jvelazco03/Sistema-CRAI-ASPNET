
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

$stage='T24_GRANT_REPLAY'
function Start-Handoff($url,$ws,$token,[string]$name,[string]$secret){
    Add-Type -AssemblyName System.Net.Http
    $handler=[Net.Http.HttpClientHandler]::new()
    $handler.CookieContainer=$ws.Cookies
    $handler.AllowAutoRedirect=$false
    $client=[Net.Http.HttpClient]::new($handler)
    $client.Timeout=[TimeSpan]::FromSeconds(30)
    $encoded='Usuario='+[uri]::EscapeDataString($name)+'&Password='+[uri]::EscapeDataString($secret)+'&__RequestVerificationToken='+[uri]::EscapeDataString($token)
    $body=[Net.Http.StringContent]::new($encoded,[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
    try {
        $result=$client.PostAsync("$url/Usuario/Login",$body).GetAwaiter().GetResult()
        try{
            if([int]$result.StatusCode -ne 302 -or $result.Headers.Location.OriginalString -notmatch '/Usuario/CompletarLogin'){throw 'Expected handoff redirect'}
        }finally{$result.Dispose()}
    }finally{$body.Dispose();$client.Dispose()}
}
$page=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable handoff -TimeoutSec 20
$prior=$handoff.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId'].Value
Start-Handoff $base $handoff (Get-Token $page.Content) 'crai_fixture' $pwd
$grant=$handoff.Cookies.GetCookies([uri]$base)['CRAI.LoginGrant']
$newId=$handoff.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId'].Value
if($null -eq $grant -or $newId -eq $prior -or $null -ne $handoff.Cookies.GetCookies([uri]$base)['.ASPXAUTH']){throw 'Invalid pre-authentication state'}
$grantValue=$grant.Value
$wrongContext=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$wrongContext.Cookies.Add([uri]$base,[Net.Cookie]::new('ASP.NET_SessionId',$prior,'/'))
$wrongContext.Cookies.Add([uri]$base,[Net.Cookie]::new('CRAI.LoginGrant',$grantValue,'/'))
$wrongReply=Invoke-WebRequest "$base/Usuario/CompletarLogin" -UseBasicParsing -WebSession $wrongContext -TimeoutSec 20
if($wrongReply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Grant accepted wrong SID'}
$completed=Invoke-WebRequest "$base/Usuario/CompletarLogin" -UseBasicParsing -WebSession $handoff -TimeoutSec 20
if($completed.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Valid grant not accepted'}
$replay=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$replay.Cookies.Add([uri]$base,[Net.Cookie]::new('ASP.NET_SessionId',$newId,'/'))
$replay.Cookies.Add([uri]$base,[Net.Cookie]::new('CRAI.LoginGrant',$grantValue,'/'))
$denied=Invoke-WebRequest "$base/Usuario/CompletarLogin" -UseBasicParsing -WebSession $replay -TimeoutSec 20
if($denied.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login' -or $null -ne $replay.Cookies.GetCookies([uri]$base)['.ASPXAUTH']){throw 'Grant replay accepted'}
$valid=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $handoff -TimeoutSec 20
if($valid.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Grant replay disrupted legitimate state'}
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
    Start-Handoff $base $multi (Get-Token $firstPage.Content) 'crai_multi' $secret
    $loginReply=Invoke-WebRequest "$otherBase/Usuario/CompletarLogin" -UseBasicParsing -WebSession $multi -TimeoutSec 30
    if($loginReply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro'){throw 'Cross-worker login handoff failed'}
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
    $logoutSid=$multi.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId'].Value
    $logoutAuth=$multi.Cookies.GetCookies([uri]$base)['.ASPXAUTH'].Value
    $page=Invoke-WebRequest "$otherBase/Libro/Index" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    $null=Invoke-WebRequest "$otherBase/Usuario/Salir" -UseBasicParsing -WebSession $multi -Method Post -Body @{__RequestVerificationToken=(Get-Token $page.Content)} -TimeoutSec 20
    $closed=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $multi -TimeoutSec 20
    if($closed.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Logout did not revoke shared state'}
    Report $stage 'PASS'
    if($env:CRAI_PHASE10 -eq '1'){ . (Join-Path $root 'scripts/phase10/Verify-Recovery.ps1') }
}finally{
    foreach($worker in @($worker1,$worker2)){if($null -ne $worker -and -not $worker.HasExited){Stop-Process -Id $worker.Id -Force -ErrorAction SilentlyContinue}}
    if(-not $wasRunning){Stop-Service aspnet_state -ErrorAction SilentlyContinue}
}
