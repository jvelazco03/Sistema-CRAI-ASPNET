# Dot-sourced only after the isolated regression has created its fixtures.
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Net.Http

function Submit-Form([string]$route,[hashtable]$body) {
    $page=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $session -TimeoutSec 20
    $body['__RequestVerificationToken']=Get-Token $page.Content
    $reply=Invoke-WebRequest "$base/$route" -UseBasicParsing -WebSession $session -Method Post -Body $body -TimeoutSec 30
    if ($reply.StatusCode -ne 200) { throw 'Form response failed' }
}
$stage='T08_EDITORIAL_CREATE_UPDATE_READ'
Submit-Form 'Editorial/Create' @{CodigoEditorial=42;Nombre='Synthetic Press';Pais='PE'}
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_editorial WHERE CodigoEditorial=42 AND Nombre='Synthetic Press'") -ne 1) { throw 'Editorial insert failed' }
Submit-Form 'Editorial/Edit/42' @{CodigoEditorial=42;Nombre='Synthetic Updated';Pais='PE'}
$detail=Invoke-WebRequest "$base/Editorial/Details/42" -UseBasicParsing -WebSession $session -TimeoutSec 20
if ($detail.Content -notmatch 'Synthetic Updated' -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_editorial WHERE CodigoEditorial=42 AND Nombre='Synthetic Updated'") -ne 1) { throw 'Editorial update failed' }
Report $stage 'PASS'

$stage='T08_BOOK_CRUD'
$book=@{CodigoLibro='CRUD001';Titulo='Synthetic CRUD';ISBN='CRUD-ISBN';CodigoEditorial=42;Precio=12;Stock=3}
Submit-Form 'Libro/Crear' $book
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='CRUD001' AND Stock=3 AND Precio=12") -ne 1) { throw 'Book insert failed' }
$book['Titulo']='Synthetic Edited';$book['Stock']=4
Submit-Form 'Libro/Editar/CRUD001' $book
$detail=Invoke-WebRequest "$base/Libro/Detalle/CRUD001" -UseBasicParsing -WebSession $session -TimeoutSec 20
if ($detail.Content -notmatch 'Synthetic Edited' -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='CRUD001' AND Stock=4") -ne 1) { throw 'Book update failed' }
$find=Invoke-WebRequest "$base/Libro/Index?searchString=Synthetic%20Edited" -UseBasicParsing -WebSession $session -TimeoutSec 20
if ($find.Content -notmatch 'Synthetic Edited') { throw 'Book search failed' }
Submit-Form 'Libro/Eliminar/CRUD001' @{id='CRUD001'}
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='CRUD001'") -ne 0) { throw 'Book delete failed' }
Report $stage 'PASS'

function New-Xlsx([string]$name,[string[]]$rows,[int]$padding=0) {
    $path=Join-Path $logDir $name
    $zip=[IO.Compression.ZipFile]::Open($path,[IO.Compression.ZipArchiveMode]::Create)
    try {
        $ns='http://schemas.openxmlformats.org/spreadsheetml/2006/main'
        $rels='http://schemas.openxmlformats.org/package/2006/relationships'
        $office='http://schemas.openxmlformats.org/officeDocument/2006/relationships'
        $files=@{
            '[Content_Types].xml'='<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>'
            '_rels/.rels'="<Relationships xmlns='$rels'><Relationship Id='rId1' Type='$office/officeDocument' Target='xl/workbook.xml'/></Relationships>"
            'xl/workbook.xml'="<workbook xmlns='$ns' xmlns:r='$office'><sheets><sheet name='Libros' sheetId='1' r:id='rId1'/></sheets></workbook>"
            'xl/_rels/workbook.xml.rels'="<Relationships xmlns='$rels'><Relationship Id='rId1' Type='$office/worksheet' Target='worksheets/sheet1.xml'/></Relationships>"
        }
        $all=@('CodigoLibro|Titulo|ISBN|CodigoEditorial|Precio|Stock') + $rows
        $xml="<worksheet xmlns='$ns'><sheetData>"
        for($i=0;$i -lt $all.Count;$i++){
            $n=$i+1;$xml+="<row r='$n'>";$cols=$all[$i].Split('|')
            for($j=0;$j -lt 6;$j++){
                $cell=([string][char](65+$j))+$n
                $val=[Security.SecurityElement]::Escape($cols[$j])
                if($i -eq 0 -or $j -lt 3){$xml+="<c r='$cell' t='inlineStr'><is><t>$val</t></is></c>"}
                else {$xml+="<c r='$cell'><v>$val</v></c>"}
            }
            $xml+='</row>'
        }
        $files['xl/worksheets/sheet1.xml']=$xml+'</sheetData></worksheet>'
        foreach($key in $files.Keys){
            $writer=[IO.StreamWriter]::new($zip.CreateEntry($key).Open())
            try{$writer.Write($files[$key])}finally{$writer.Dispose()}
        }
        if($padding -gt 0){
            $entry=$zip.CreateEntry('padding.bin').Open()
            try{$chunk=New-Object byte[] 1024;for($i=0;$i -lt $padding;$i++){$entry.Write($chunk,0,$chunk.Length)}}finally{$entry.Dispose()}
        }
    }finally{$zip.Dispose()}
    return $path
}
function Send-Xlsx([string]$path,[int]$expected) {
    $form=Invoke-WebRequest "$base/Libro/Importar" -UseBasicParsing -WebSession $session -TimeoutSec 20
    $h=[Net.Http.HttpClientHandler]::new()
    $h.CookieContainer=$session.Cookies
    $client=[Net.Http.HttpClient]::new($h)
    $client.Timeout=[TimeSpan]::FromSeconds(30)
    $multi=[Net.Http.MultipartFormDataContent]::new()
    try{
        $multi.Add([Net.Http.StringContent]::new((Get-Token $form.Content)),'__RequestVerificationToken')
        $part=[Net.Http.ByteArrayContent]::new([IO.File]::ReadAllBytes($path))
        $part.Headers.ContentType=[Net.Http.Headers.MediaTypeHeaderValue]::new('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
        $multi.Add($part,'archivoExcel',[IO.Path]::GetFileName($path))
        $response=$client.PostAsync("$base/Libro/Importar",$multi).GetAwaiter().GetResult()
        try{if([int]$response.StatusCode -ne $expected){throw 'Unexpected upload response'}}finally{$response.Dispose()}
    }finally{$multi.Dispose();$client.Dispose()}
}
$stage='T09_EXCEL_VALID'
$valid=New-Xlsx 'valid.xlsx' @('XLS0001|Synthetic Excel|XLS-ISBN|42|13|5')
Send-Xlsx $valid 200
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='XLS0001' AND Stock=5 AND Precio=13") -ne 1) { throw 'Excel row missing' }
Report $stage 'PASS'
$stage='T09_EXCEL_INVALID'
$invalid=New-Xlsx 'invalid.xlsx' @('XLS0002|Valid first|XLS-ISBN2|42|13|5','XLS0003|Invalid second|XLS-ISBN3|42|13|-1')
Send-Xlsx $invalid 400
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro IN ('XLS0002','XLS0003')") -ne 0){throw 'Invalid workbook inserted rows'}
$malformed=Join-Path $logDir 'malformed.xlsx';[IO.File]::WriteAllText($malformed,'not a workbook')
Send-Xlsx $malformed 400
$wrong=Join-Path $logDir 'wrong.txt';Copy-Item $valid $wrong
Send-Xlsx $wrong 400
Report $stage 'PASS'
$stage='T09_EXCEL_LIMITS'
$large=Join-Path $logDir 'large.xlsx';[IO.File]::WriteAllBytes($large,(New-Object byte[] (2*1024*1024+1)))
Send-Xlsx $large 400
$expanded=New-Xlsx 'expanded.xlsx' @('XLS0004|Expanded|XLS-ISBN4|42|13|5') 17408
if((Get-Item $expanded).Length -gt 2MB){throw 'Expanded fixture not compressed'}
Send-Xlsx $expanded 400
$many=@(1..501 | ForEach-Object { ('X{0:000000}|Synthetic|ISBN|42|1|1' -f $_) })
$rows=New-Xlsx 'rows.xlsx' $many
Send-Xlsx $rows 400
if ((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro LIKE 'X%'") -ne 1){throw 'Limit failure inserted rows'}
Report $stage 'PASS'

$stage='T10_EXCEL_CONTENT'
$exportPath=Join-Path $logDir 'export.xlsx'
Invoke-WebRequest "$base/Libro/Exportar" -UseBasicParsing -WebSession $session -TimeoutSec 30 -OutFile $exportPath
$zip=[IO.Compression.ZipFile]::OpenRead($exportPath)
try{
    $s=$zip.GetEntry('xl/worksheets/sheet1.xml')
    $sr=[IO.StreamReader]::new($s.Open());try{[xml]$sheet=$sr.ReadToEnd()}finally{$sr.Dispose()}
    $strings=@();$ss=$zip.GetEntry('xl/sharedStrings.xml')
    if($ss){$sr=[IO.StreamReader]::new($ss.Open());try{[xml]$sx=$sr.ReadToEnd()}finally{$sr.Dispose()};$strings=@($sx.SelectNodes("//*[local-name()='si']") | ForEach-Object {$_.InnerText})}
    $decoded=@()
    foreach($row in $sheet.SelectNodes("//*[local-name()='row']")){
        $cells=@()
        foreach($cell in $row.SelectNodes("*[local-name()='c']")){
            $v=$cell.SelectSingleNode("*[local-name()='v']")
            if($cell.GetAttribute('t') -eq 's'){$cells+=$strings[[int]$v.InnerText]}
            elseif($cell.GetAttribute('t') -eq 'inlineStr'){$cells+=$cell.SelectSingleNode("*[local-name()='is']").InnerText}
            elseif($v){$cells+=$v.InnerText}else{$cells+=''}
        }
        $decoded+=($cells -join '|')
    }
    if($decoded -notcontains 'CodigoLibro|Titulo|ISBN|CodigoEditorial|Precio|Stock' -or $decoded -notcontains 'XLS0001|Synthetic Excel|XLS-ISBN|42|13|5'){throw 'Export content mismatch'}
}finally{$zip.Dispose()}
Report $stage 'PASS'
$catalog=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $session -TimeoutSec 20
