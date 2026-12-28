# Run only in the existing disposable regression, with generated users/books.
$stage='T22_ABUSE_PREFLIGHT'
if($base -ne 'http://localhost:54821' -or $database -ne 'CRAI_F2' -or $instance -notmatch '^CRAI_[a-f0-9]{12}$'){throw 'Disposable fixture required'}
Add-Type -AssemblyName System.Net.Http
Start-Sleep -Seconds 3
$abuseSecret=[guid]::NewGuid().ToString('N')
Sql-Exec $conn "INSERT INTO tb_usuario(NombreUsuario,Clave,IdRol) VALUES ('crai_abuse_a',@p,1),('crai_abuse_b',@p,2),('crai_abuse_limit',@p,2); INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('ABU0001','Abuse fixture A','ABU-A',1,11,8),('ABU0002','Abuse fixture B','ABU-B',1,13,4),('ABU0003','Abuse fixture C','ABU-C',1,17,2)" @{'@p'=(New-PasswordHash $abuseSecret)}
$abuseAId=[int](Sql-Scalar $conn "SELECT IdUsuario FROM tb_usuario WHERE NombreUsuario='crai_abuse_a'")
$abuseBId=[int](Sql-Scalar $conn "SELECT IdUsuario FROM tb_usuario WHERE NombreUsuario='crai_abuse_b'")
$abuseBefore=[int](Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera')
function New-AbuseSession([string]$name) {
    $p=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable ws -TimeoutSec 20
    $reply=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $ws -Method Post -Body @{Usuario=$name;Password=$abuseSecret;__RequestVerificationToken=(Get-Token $p.Content)} -TimeoutSec 30
    if($reply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Libro' -or @($ws.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -ne 1){throw 'Fixture login failed'}
    return $ws
}
function Get-AbusePage($ws,[string]$route='Venta/VerCarrito') {
    $r=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $ws -TimeoutSec 20
    if($r.BaseResponse.ResponseUri.AbsolutePath -match '/Usuario/Login'){throw 'Fixture session not authorized'}
    return $r
}
function Post-Abuse($ws,[string]$route,[hashtable]$body,[string]$token) {
    $body['__RequestVerificationToken']=$token
    return (Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $ws -Method Post -Body $body -TimeoutSec 30)
}
# Session fixtures are independent even for two sessions of the same account.
$abuseA=New-AbuseSession 'crai_abuse_a'
$abuseB=New-AbuseSession 'crai_abuse_b'
$abuseA2=New-AbuseSession 'crai_abuse_a'
$abuseCatA=Get-AbusePage $abuseA 'Libro/Index'
$abuseCatB=Get-AbusePage $abuseB 'Libro/Index'
$abuseCatA2=Get-AbusePage $abuseA2 'Libro/Index'
Report $stage 'PASS'

$stage='T22_CROSS_SESSION_CSRF'
Expect-Status "$base/Venta/AgregarCarrito" $abuseB @{codigo='ABU0001';cantidad='1';__RequestVerificationToken=(Get-Token $abuseCatA.Content)} 400
Expect-Status "$base/Venta/AgregarCarrito" $abuseA2 @{codigo='ABU0001';cantidad='1';__RequestVerificationToken=(Get-Token $abuseCatA.Content)} 400
Expect-Status "$base/Usuario/Salir" $abuseB @{__RequestVerificationToken=(Get-Token $abuseCatA.Content)} 400
# Rejected requests must not mutate either basket or stock.
foreach($ws in @($abuseA,$abuseB,$abuseA2)){
    $r=Get-AbusePage $ws
    if($r.Content -match 'ABU000[123]'){throw 'Cross-session write changed basket'}
}
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne $abuseBefore){throw 'Unexpected sale'}
Report $stage 'PASS'

$stage='T22_ROLE_IDENTITY'
$abuseCatB=Get-AbusePage $abuseB 'Libro/Index'
$deny=Post-Abuse $abuseB 'Libro/Editar/ABU0001' @{CodigoLibro='ABU0001';Titulo='Denied fixture';ISBN='ABU-A';CodigoEditorial='1';Precio='1';Stock='99'} (Get-Token $abuseCatB.Content)
if($deny.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Role write allowed'}
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='ABU0001' AND Stock=8 AND Precio=11") -ne 1){throw 'Denied role write mutated data'}
# A separate request context with inconsistent identity/session must be rejected.
$mixed=[Microsoft.PowerShell.Commands.WebRequestSession]::new()
$authCookie=$abuseA.Cookies.GetCookies([uri]$base)['.ASPXAUTH']
$sidCookie=$abuseB.Cookies.GetCookies([uri]$base)['ASP.NET_SessionId']
if($null -eq $authCookie -or $null -eq $sidCookie){throw 'Fixture cookie missing'}
$mixed.Cookies.Add([uri]$base,[Net.Cookie]::new($authCookie.Name,$authCookie.Value,'/'))
$mixed.Cookies.Add([uri]$base,[Net.Cookie]::new($sidCookie.Name,$sidCookie.Value,'/'))
$deniedMix=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $mixed -TimeoutSec 20
if($deniedMix.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Inconsistent identity accepted'}
Report $stage 'PASS'

$stage='T22_BASKET_ISOLATION'
$abuseCatA=Get-AbusePage $abuseA 'Libro/Index'
$abuseCatB=Get-AbusePage $abuseB 'Libro/Index'
$abuseCartA=Post-Abuse $abuseA 'Venta/AgregarCarrito' @{codigo='ABU0001';cantidad='1'} (Get-Token $abuseCatA.Content)
$abuseCartB=Post-Abuse $abuseB 'Venta/AgregarCarrito' @{codigo='ABU0002';cantidad='1'} (Get-Token $abuseCatB.Content)
if($abuseCartA.Content -notmatch 'ABU0001' -or $abuseCartA.Content -match 'ABU0002' -or $abuseCartB.Content -notmatch 'ABU0002' -or $abuseCartB.Content -match 'ABU0001'){throw 'Basket isolation failed'}
$other=Get-AbusePage $abuseA2
if($other.Content -match 'ABU0001|ABU0002'){throw 'Same account session shares basket'}
$abuseCartB=Post-Abuse $abuseB 'Venta/QuitarCarrito' @{codigo='ABU0001'} (Get-Token $abuseCartB.Content)
if($abuseCartB.Content -notmatch 'ABU0002' -or (Get-AbusePage $abuseA).Content -notmatch 'ABU0001'){throw 'Cross-basket remove changed owner state'}
Report $stage 'PASS'

$stage='T22_RETRY_ADD_BOUNDS'
$abuseCartA=Post-Abuse $abuseA 'Venta/AgregarCarrito' @{codigo='ABU0001';cantidad='7'} (Get-Token $abuseCartA.Content)
Expect-Status "$base/Venta/AgregarCarrito" $abuseA @{codigo='ABU0001';cantidad='1';__RequestVerificationToken=(Get-Token $abuseCartA.Content)} 400
if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='ABU0001'") -ne 8 -or (Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne $abuseBefore){throw 'Cart add mutated persistent state'}
Report $stage 'PASS'

$stage='T22_RETRY_CHECKOUT'
$checkoutToken=Get-Token $abuseCartA.Content
$checkoutOp=Get-Operation $abuseCartA.Content
$handler=[Net.Http.HttpClientHandler]::new();$handler.CookieContainer=$abuseA.Cookies;$handler.AllowAutoRedirect=$false
$client=[Net.Http.HttpClient]::new($handler);$client.Timeout=[TimeSpan]::FromSeconds(40)
$encoded='__RequestVerificationToken='+[uri]::EscapeDataString($checkoutToken)+'&operacionId='+$checkoutOp
$ct1=[Net.Http.StringContent]::new($encoded,[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
$ct2=[Net.Http.StringContent]::new($encoded,[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
try{
    $task1=$client.PostAsync("$base/Venta/ProcesarVenta",$ct1)
    $task2=$client.PostAsync("$base/Venta/ProcesarVenta",$ct2)
    $reply1=$task1.GetAwaiter().GetResult();$reply2=$task2.GetAwaiter().GetResult()
    try{if([int]$reply1.StatusCode -ne 302 -or [int]$reply2.StatusCode -ne 302){throw 'Retry response unexpected'}}finally{$reply1.Dispose();$reply2.Dispose()}
}finally{$ct1.Dispose();$ct2.Dispose();$client.Dispose()}
$null=Post-Abuse $abuseA 'Venta/ProcesarVenta' @{operacionId=$checkoutOp} $checkoutToken
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne ($abuseBefore+1) -or
   (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle d INNER JOIN tb_venta_cabecera c ON c.IdVenta=d.IdVenta WHERE d.CodigoLibro='ABU0001' AND d.Cantidad=8 AND d.PrecioUnitario=11 AND c.IdUsuario=$abuseAId AND c.Total=88") -ne 1 -or
   (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='ABU0001'") -ne 0){throw 'Duplicate checkout or stock invariant failed'}
if((Get-AbusePage $abuseA).Content -match 'ABU0001' -or (Get-AbusePage $abuseB).Content -notmatch 'ABU0002'){throw 'Checkout changed another basket or did not clear its own'}
Report $stage 'PASS'

$stage='T22_OWNER_BINDING'
$abuseCartB=Get-AbusePage $abuseB
$null=Post-Abuse $abuseB 'Venta/ProcesarVenta' @{operacionId=(Get-Operation $abuseCartB.Content);IdUsuario=$abuseAId;totalVenta='1';precio='1'} (Get-Token $abuseCartB.Content)
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne ($abuseBefore+2) -or
   (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle d INNER JOIN tb_venta_cabecera c ON c.IdVenta=d.IdVenta WHERE d.CodigoLibro='ABU0002' AND d.Cantidad=1 AND d.PrecioUnitario=13 AND c.IdUsuario=$abuseBId AND c.Total=13") -ne 1 -or
   (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='ABU0002'") -ne 3){throw 'Sale owner or authoritative price failed'}
Report $stage 'PASS'

$stage='T22_RETRY_AFTER_FAILURE'
$abuseCatA=Get-AbusePage $abuseA 'Libro/Index'
$abuseCartA=Post-Abuse $abuseA 'Venta/AgregarCarrito' @{codigo='ABU0003';cantidad='2'} (Get-Token $abuseCatA.Content)
Sql-Exec $conn "UPDATE tb_libro SET Stock=1 WHERE CodigoLibro='ABU0003'"
$failToken=Get-Token $abuseCartA.Content
$failOp=Get-Operation $abuseCartA.Content
for($i=0;$i -lt 2;$i++){
    $retry=Post-Abuse $abuseA 'Venta/ProcesarVenta' @{operacionId=$failOp} $failToken
    if($retry.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Venta/VerCarrito' -or $retry.Content -notmatch 'ABU0003'){throw 'Failure did not retain own basket'}
}
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne ($abuseBefore+2) -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='ABU0003'") -ne 1){throw 'Failed retry mutated data'}
Sql-Exec $conn "UPDATE tb_libro SET Stock=2 WHERE CodigoLibro='ABU0003'"
$null=Post-Abuse $abuseA 'Venta/ProcesarVenta' @{operacionId=$failOp} $failToken
$null=Post-Abuse $abuseA 'Venta/ProcesarVenta' @{operacionId=$failOp} $failToken
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne ($abuseBefore+3) -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle d INNER JOIN tb_venta_cabecera c ON c.IdVenta=d.IdVenta WHERE d.CodigoLibro='ABU0003' AND d.Cantidad=2 AND d.PrecioUnitario=17 AND c.IdUsuario=$abuseAId AND c.Total=34") -ne 1 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='ABU0003'") -ne 0){throw 'Retry recovery invariant failed'}
Report $stage 'PASS'

$stage='T22_LOGIN_RETRY_SESSIONS'
$wrong=[guid]::NewGuid().ToString('N')
for($i=0;$i -lt 5;$i++){
    $p=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable attemptSession -TimeoutSec 20
    $r=Post-Abuse $attemptSession 'Usuario/Login' @{Usuario='crai_abuse_limit';Password=$wrong} (Get-Token $p.Content)
    if($r.StatusCode -ne 200 -or @($attemptSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'Invalid login accepted'}
}
$p=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable attemptSession -TimeoutSec 20
$blocked=$false
try{$null=Post-Abuse $attemptSession 'Usuario/Login' @{Usuario=' CRAI_ABUSE_LIMIT ';Password=$abuseSecret} (Get-Token $p.Content)}
catch{if($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 429 -and $_.Exception.Response.Headers['Retry-After'] -eq '900'){$blocked=$true}else{throw}}
if(-not $blocked -or @($attemptSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'New session bypassed retry control'}
$null=New-AbuseSession 'crai_abuse_b'
Report $stage 'PASS'
