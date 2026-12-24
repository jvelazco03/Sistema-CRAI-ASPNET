# Dot-sourced only inside the isolated regression. No real data or deployment.
$stage='T20_PORTFOLIO'
if($base -ne 'http://localhost:54821' -or $database -ne 'CRAI_F2' -or $instance -notmatch '^CRAI_[a-f0-9]{12}$'){throw 'Disposable fixture required'}
try{
  Sql-Exec $conn "INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('P600001','Muestra CRAI: Arquitectura de software','PORTFOLIO-01',1,25.50,12),('P600002','Muestra CRAI: Fundamentos de C#','PORTFOLIO-02',1,18,4),('P600003','Muestra CRAI: Bases de datos SQL','PORTFOLIO-03',1,32,18),('P600004','Muestra CRAI: Redes y seguridad','PORTFOLIO-04',1,20,0),('P600005','Muestra CRAI: Desarrollo web','PORTFOLIO-05',1,28,7)"
  $portfolioLog=Join-Path $logDir 'portfolio.log'
  & $node (Join-Path $root 'scripts/phase6/Capture-Portfolio.cjs') *> $portfolioLog
  $portfolioCode=$LASTEXITCODE
  if($portfolioCode -ne 0){
    Get-Content $portfolioLog | Where-Object {$_ -match '^CRAI_CAPTURE_FAILURE=[A-Za-z]+$'} | ForEach-Object {Write-Host $_}
    throw 'Capture blocked'
  }
  if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE CodigoLibro LIKE 'P60000%'") -ne 5){throw 'Synthetic fixture mismatch'}
  # Only validated JPEG payload lines, never HTML, credential, cookie or raw logs.
  $captureLines=@(Get-Content $portfolioLog | Where-Object {$_ -match '^CRAI_CAPTURE (login|catalog|mobile|cart) [0-9]+/[0-9]+ [A-Za-z0-9+/=]+$'})
  if($captureLines.Count -lt 4){throw 'Missing capture payloads'}
  $captureLines | ForEach-Object {Write-Host $_}
  Get-Content $portfolioLog | Where-Object {$_ -match '^CRAI_CAPTURE_META (login|catalog|mobile|cart) [0-9]+ [a-f0-9]{64}$'} | ForEach-Object {Write-Host $_}
}finally{
  Sql-Exec $conn "DELETE FROM tb_libro WHERE CodigoLibro LIKE 'P60000%'"
}
Report $stage 'PASS'
