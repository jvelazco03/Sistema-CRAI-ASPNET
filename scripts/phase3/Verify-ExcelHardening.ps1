# New-Xlsx and Send-Xlsx are provided by Verify-Extended.ps1.
function Change-Xlsx([string]$path,[scriptblock]$transform){
 $zip=[IO.Compression.ZipFile]::Open($path,[IO.Compression.ZipArchiveMode]::Update)
 try{
  $entry=$zip.GetEntry('xl/worksheets/sheet1.xml')
  $reader=[IO.StreamReader]::new($entry.Open());try{$xml=$reader.ReadToEnd()}finally{$reader.Dispose()}
  $entry.Delete();$writer=[IO.StreamWriter]::new($zip.CreateEntry('xl/worksheets/sheet1.xml').Open())
  try{$writer.Write((& $transform $xml))}finally{$writer.Dispose()}
 }finally{$zip.Dispose()}
}
$stage='T09_EXCEL_ATOMIC'
# First row is new, second duplicates an existing database row: the entire transaction must roll back.
$atomic=New-Xlsx 'atomic.xlsx' @('ATM0001|Atomic first|ATM-ISBN|42|10|5','XLS0001|Existing duplicate|XLS-ISBN|42|13|5')
Send-Xlsx $atomic 400
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='ATM0001'") -ne 0 -or (Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro='XLS0001'") -ne 1){throw 'Atomic import rollback failed'}
Report $stage 'PASS'
$stage='T09_EXCEL_STRICT'
$head=New-Xlsx 'wrong-header.xlsx' @('ATM0002|Wrong header|ATM-ISBN|42|10|5')
Change-Xlsx $head {param($x) $x.Replace('CodigoLibro','WrongHeader')}
Send-Xlsx $head 400
$formula=New-Xlsx 'formula.xlsx' @('ATM0003|Formula|ATM-ISBN|42|10|5')
Change-Xlsx $formula {param($x) $x.Replace("<c r='E2'><v>10</v></c>","<c r='E2'><f>1+9</f><v>10</v></c>")}
Send-Xlsx $formula 400
$fraction=New-Xlsx 'fraction.xlsx' @('ATM0004|Fraction stock|ATM-ISBN|42|10|1.5')
Send-Xlsx $fraction 400
$precision=New-Xlsx 'precision.xlsx' @('ATM0005|Fraction price|ATM-ISBN|42|10.123|5')
Send-Xlsx $precision 400
$duplicate=New-Xlsx 'duplicate.xlsx' @('ATM0006|First|ATM-ISBN|42|10|5','ATM0006|Second|ATM-ISBN|42|10|5')
Send-Xlsx $duplicate 400
$entries=New-Xlsx 'entries.xlsx' @('ATM0007|Too many entries|ATM-ISBN|42|10|5')
$zip=[IO.Compression.ZipFile]::Open($entries,[IO.Compression.ZipArchiveMode]::Update)
try{1..260|ForEach-Object{[void]$zip.CreateEntry("padding/entry$_")}}finally{$zip.Dispose()}
Send-Xlsx $entries 400
$external=New-Xlsx 'external.xlsx' @('ATM0008|External relation|ATM-ISBN|42|10|5')
$zip=[IO.Compression.ZipFile]::Open($external,[IO.Compression.ZipArchiveMode]::Update)
try{
 $rel=$zip.GetEntry('xl/_rels/workbook.xml.rels')
 $reader=[IO.StreamReader]::new($rel.Open());try{$x=$reader.ReadToEnd()}finally{$reader.Dispose()}
 $rel.Delete();$writer=[IO.StreamWriter]::new($zip.CreateEntry('xl/_rels/workbook.xml.rels').Open())
 try{$writer.Write($x.Replace('</Relationships>',"<Relationship Id='externalTest' Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink' Target='https://example.invalid/' TargetMode='External'/></Relationships>"))}finally{$writer.Dispose()}
}finally{$zip.Dispose()}
Send-Xlsx $external 400
if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro LIKE 'ATM%'") -ne 0){throw 'Invalid strict fixture wrote rows'}
Report $stage 'PASS'
