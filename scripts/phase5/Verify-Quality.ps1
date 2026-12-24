# Only runs inside the existing isolated Windows regression. No external targets.
$stage='T19_CATALOG_LOAD'
if($base -ne 'http://localhost:54821' -or $database -ne 'CRAI_F2' -or $instance -notmatch '^CRAI_[a-f0-9]{12}$'){throw 'Disposable fixture required'}
$fixtureCount=2000
try{
    Sql-Exec $conn "WITH n AS (SELECT TOP (2000) ROW_NUMBER() OVER(ORDER BY a.object_id,b.object_id) AS i FROM sys.all_objects a CROSS JOIN sys.all_objects b) INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) SELECT 'Q'+RIGHT('000000'+CONVERT(varchar(6),i),6),'CRAI Quality '+CONVERT(varchar(6),i),'Q-FIXTURE',1,10,3 FROM n"
    if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE ISBN='Q-FIXTURE'") -ne $fixtureCount){throw 'Fixture count mismatch'}
    Report 'T19_FIXTURE_BOOKS' ([string]$fixtureCount)
    $qualityLog=Join-Path $logDir 'quality.log'
    & $node (Join-Path $root 'scripts/phase5/Verify-Quality.cjs') *> $qualityLog
    $qualityCode=$LASTEXITCODE
    $qualityMarkers=@(Get-Content $qualityLog | Where-Object {$_ -match '^CRAI_EVIDENCE T19_[A-Z0-9_]+=(?:PASS|[0-9]+)$'})
    $qualityMarkers|ForEach-Object {Write-Host $_}
    if($qualityCode -ne 0 -or @($qualityMarkers|Where-Object {$_ -match '=PASS$'}).Count -ne 4){throw 'Advanced quality verification failed'}
    if((Sql-Scalar $conn "SELECT COUNT(*) FROM tb_libro WHERE ISBN='Q-FIXTURE' AND Stock=3 AND Precio=10") -ne $fixtureCount){throw 'Read-only load mutated inventory'}
    Report 'T19_LOAD_INTEGRITY' 'PASS'
}finally{
    Sql-Exec $conn "DELETE FROM tb_libro WHERE ISBN='Q-FIXTURE'"
}
Report $stage 'PASS'
