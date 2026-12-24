$ErrorActionPreference='Stop'
function Evidence($key,$value){Write-Host ("CRAI_EVIDENCE {0}={1}" -f $key,$value)}
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location $root
$manifests=@(git ls-files '*packages.config')
$packages=@(foreach($path in $manifests){[xml]$doc=Get-Content -LiteralPath $path -Raw;foreach($pkg in $doc.packages.package){[pscustomobject]@{id=[string]$pkg.id;version=[string]$pkg.version}}})
$packages=@($packages | Sort-Object id,version -Unique)
if($packages.Count -eq 0){throw 'No dependency inventory'}
$queries=@($packages | ForEach-Object { @{package=@{name=$_.id;ecosystem='NuGet'};version=$_.version} })
# Check browser packages using the npm coordinates too, where relevant.
foreach($mapping in @(@{nuget='jQuery';npm='jquery'},@{nuget='bootstrap';npm='bootstrap'},@{nuget='jQuery.Validation';npm='jquery-validation'},@{nuget='Modernizr';npm='modernizr'})){
    foreach($p in @($packages | Where-Object id -eq $mapping.nuget)){$queries+=@{package=@{name=$mapping.npm;ecosystem='npm'};version=$p.version}}
}
$validation=@($packages | Where-Object id -eq 'jQuery.Validation')
if($validation.Count -ne 1){throw 'Unexpected validation package inventory'}
foreach($file in @('jquery.validate.js','jquery.validate.min.js')){
    $asset=Get-Content -LiteralPath (Join-Path 'Gestion de biblotecas vFinal/Scripts' $file) -Raw
    if($asset -notmatch ('jQuery Validation Plugin\s*-?\s*v'+[regex]::Escape($validation[0].version)+'\b')){throw 'Validation asset version mismatch'}
}
if(Test-Path 'Gestion de biblotecas vFinal/Scripts/jquery.validate-vsdoc.js'){throw 'Old design-time copy remains'}
Evidence 'T16_VALIDATION_ASSETS' 'MATCH_MANIFEST'
Evidence 'T16_MANIFESTS' $manifests.Count
Evidence 'T16_NUGET_PACKAGES' $packages.Count
Evidence 'T16_OSV_QUERIES' $queries.Count
$dependencyGate=$false
try{
    $answer=Invoke-RestMethod -Uri 'https://api.osv.dev/v1/querybatch' -Method Post -ContentType 'application/json' -Body (@{queries=$queries}|ConvertTo-Json -Depth 6 -Compress) -TimeoutSec 45
    if(@($answer.results).Count -ne $queries.Count){throw 'Incomplete advisory response'}
    $hits=0;$ids=@()
    for($i=0;$i -lt $queries.Count;$i++){
        $result=$answer.results[$i]
        if($result.next_page_token){throw 'Advisory response requires pagination'}
        if($result.vulns){
            $hits++;$ids+=@($result.vulns | ForEach-Object {$_.id})
            # Public package coordinates and public advisory IDs only, never raw response bodies.
            foreach($v in $result.vulns){
                $q=$queries[$i]
                Evidence 'T16_PUBLIC_ADVISORY' ("{0}|{1}|{2}|{3}" -f $q.package.ecosystem,$q.package.name,$q.version,$v.id)
            }
        }
    }
    Evidence 'T16_OSV_MATCHED_QUERIES' $hits
    Evidence 'T16_OSV_UNIQUE_ADVISORIES' @($ids|Sort-Object -Unique).Count
    if($hits -gt 0){Evidence 'T16_DEPENDENCIES' 'FINDINGS_REQUIRE_REMEDIATION'}
    else{Evidence 'T16_DEPENDENCIES' 'NO_KNOWN_MATCHES_IN_SCOPE';$dependencyGate=$true}
}catch{Evidence 'T16_DEPENDENCIES' 'BLOCKED_OR_INCOMPLETE';Evidence 'T16_OSV_ERROR_TYPE' $_.Exception.GetType().Name}
# Limited heuristic history scan: report only counts, never values or matching paths.
$commits=@(git rev-list HEAD)
$historical=0
$pattern='(BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{30,}|AKIA[A-Z0-9]{16}|(password|pwd)[[:space:]]*=[[:space:]]*[^;[:space:]"]+)'
foreach($sha in $commits){
    $matches=@(git grep -I -l -i -E $pattern $sha -- '*.config' '*.cs' '*.sql' '*.json' '*.yml' '*.env' 2>$null)
    if($LASTEXITCODE -gt 1){throw 'History scan failed'}
    if($matches.Count -gt 0){$historical++}
}
Evidence 'T16_HISTORY_COMMITS' $commits.Count
Evidence 'T16_HISTORY_COMMITS_WITH_INDICATORS' $historical
Evidence 'T16_HISTORY' 'HEURISTIC_ONLY_REVIEW_REQUIRED'

if(-not $dependencyGate){Evidence 'T19_DEPENDENCY_GATE' 'NOT_PASS';exit 1}
Evidence 'T19_DEPENDENCY_GATE' 'PASS'
exit 0
