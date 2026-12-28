# Runs only within the disposable IIS/SQL regression environment.
$stage='T04_ANONYMOUS_MATRIX'
$adminRoutes=@('Libro/Crear','Libro/Editar/F200001','Libro/Eliminar/F200001','Libro/Importar','Libro/Exportar','Editorial/Create','Editorial/Edit/1')
$readRoutes=@('Libro/Index','Libro/Detalle/F200001','Editorial/Index','Editorial/Details/1','Venta/VerCarrito')
foreach($route in ($adminRoutes+$readRoutes)){
    $reply=Invoke-WebRequest "$base/$route" -UseBasicParsing -TimeoutSec 20
    if($reply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Anonymous route allowed'}
}
Report $stage 'PASS'
$stage='T05_ROLE_MATRIX'
foreach($route in $adminRoutes){
    $reply=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $readerSession -TimeoutSec 20
    if($reply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Reader admin GET allowed'}
}
foreach($route in $readRoutes){
    $reply=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $readerSession -TimeoutSec 20
    if($reply.StatusCode -ne 200 -or $reply.BaseResponse.ResponseUri.AbsolutePath -match '/Usuario/Login'){throw 'Reader read route denied'}
}
$readerPage=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $readerSession -TimeoutSec 20
$readerToken=Get-Token $readerPage.Content
$writeRoutes=@('Libro/Crear','Libro/Editar/F200001','Libro/Eliminar/F200001','Libro/Importar','Editorial/Create','Editorial/Edit/1')
foreach($route in $writeRoutes){
    $reply=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $readerSession -Method Post -Body @{__RequestVerificationToken=$readerToken;CodigoLibro='F200001';id='F200001'} -TimeoutSec 20
    if($reply.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Reader admin POST allowed'}
}
if((Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'") -ne 3){throw 'Reader request changed catalog'}
Report $stage 'PASS'

$stage='T06_CSRF_MATRIX'
$mutations=$writeRoutes+@('Venta/AgregarCarrito','Venta/QuitarCarrito','Venta/ProcesarVenta','Usuario/Salir')
foreach($route in $mutations){
    Expect-Status "$base/$route" $session @{codigo='F200001';id='F200001';cantidad='1'} 400
    Expect-Status "$base/$route" $session @{codigo='F200001';id='F200001';cantidad='1';__RequestVerificationToken='invalid-token'} 400
}
$anonymousLogin=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable antiSession -TimeoutSec 20
Expect-Status "$base/Usuario/Login" $antiSession @{Usuario='crai_fixture';Password=$pwd} 400
Expect-Status "$base/Usuario/Login" $antiSession @{Usuario='crai_fixture';Password=$pwd;__RequestVerificationToken='invalid-token'} 400
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne 2 -or (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='F200001'") -ne 3){throw 'Invalid request modified state'}
Report $stage 'PASS'

$stage='T13_CONCURRENCY_WEB'
Add-Type -AssemblyName System.Net.Http
Sql-Exec $conn "INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('CNC0001','Concurrent web fixture','CNC-ISBN',1,9,1)"
# Use two independent sessions and users, each with its own cart and anti-forgery token.
$p1=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable race1 -TimeoutSec 20
Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $race1 -Method Post -Body @{Usuario='crai_fixture';Password=$pwd;__RequestVerificationToken=(Get-Token $p1.Content)} -TimeoutSec 30 | Out-Null
$p2=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable race2 -TimeoutSec 20
Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $race2 -Method Post -Body @{Usuario='crai_reader';Password=$pwd;__RequestVerificationToken=(Get-Token $p2.Content)} -TimeoutSec 30 | Out-Null
foreach($race in @($race1,$race2)){
    if(@($race.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -eq 0){throw 'Race login failed'}
}
$cat1=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $race1 -TimeoutSec 20
$cat2=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $race2 -TimeoutSec 20
$cart1=Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $race1 -Method Post -Body @{codigo='CNC0001';cantidad='1';__RequestVerificationToken=(Get-Token $cat1.Content)} -TimeoutSec 20
$cart2=Invoke-WebRequest "$base/Venta/AgregarCarrito" -UseBasicParsing -WebSession $race2 -Method Post -Body @{codigo='CNC0001';cantidad='1';__RequestVerificationToken=(Get-Token $cat2.Content)} -TimeoutSec 20
if($cart1.Content -notmatch 'Concurrent web fixture' -or $cart2.Content -notmatch 'Concurrent web fixture'){throw 'Race cart setup failed'}
$h1=[Net.Http.HttpClientHandler]::new();$h1.CookieContainer=$race1.Cookies;$h1.AllowAutoRedirect=$false
$h2=[Net.Http.HttpClientHandler]::new();$h2.CookieContainer=$race2.Cookies;$h2.AllowAutoRedirect=$false
$c1=[Net.Http.HttpClient]::new($h1);$c2=[Net.Http.HttpClient]::new($h2)
$c1.Timeout=[TimeSpan]::FromSeconds(30);$c2.Timeout=[TimeSpan]::FromSeconds(30)
$b1=[Net.Http.StringContent]::new('__RequestVerificationToken='+[uri]::EscapeDataString((Get-Token $cart1.Content))+'&operacionId='+(Get-Operation $cart1.Content),[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
$b2=[Net.Http.StringContent]::new('__RequestVerificationToken='+[uri]::EscapeDataString((Get-Token $cart2.Content))+'&operacionId='+(Get-Operation $cart2.Content),[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
try {
    $t1=$c1.PostAsync("$base/Venta/ProcesarVenta",$b1)
    $t2=$c2.PostAsync("$base/Venta/ProcesarVenta",$b2)
    $r1=$t1.GetAwaiter().GetResult();$r2=$t2.GetAwaiter().GetResult()
    try {
        if([int]$r1.StatusCode -ne 302 -or [int]$r2.StatusCode -ne 302){throw 'Race response unexpected'}
    }finally{$r1.Dispose();$r2.Dispose()}
}finally{$b1.Dispose();$b2.Dispose();$c1.Dispose();$c2.Dispose()}
if((Sql-Scalar $conn 'SELECT COUNT(*) FROM tb_venta_cabecera') -ne 3 -or
   (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_venta_detalle WHERE CodigoLibro='CNC0001' AND Cantidad=1 AND PrecioUnitario=9") -ne 1 -or
   (Sql-Scalar $conn "SELECT Stock FROM tb_libro WHERE CodigoLibro='CNC0001'") -ne 0){throw 'Web concurrency invariant failed'}
Report $stage 'PASS'
