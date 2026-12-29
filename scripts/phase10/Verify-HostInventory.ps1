# Test format, not the actual readiness of the temporary hosted runner.
$ErrorActionPreference='Stop'
$exe=(Get-Command powershell.exe).Source
$output=& $exe -NoProfile -File (Join-Path $PSScriptRoot 'Get-LabReadiness.ps1')
$code=$LASTEXITCODE
$expected=@('GIT','NUGET','NODE','NPM','MSBUILD','NET48_TARGETING_PACK','FRAMEWORK_COMPILER','NET48_RUNTIME','LOCALDB','IIS_EXPRESS','EDGE','STATE_SERVICE','STATE_SERVICE_PERMISSION','LAB_PORTS_FREE')
if($code -notin 0,1){throw 'Inventory execution failed'}
foreach($key in $expected){if(@($output|Where-Object {$_ -match "^CRAI_HOST $key=(PASS|MISSING)$"}).Count -ne 1){throw 'Inventory check missing'}}
if(@($output|Where-Object {$_ -notmatch '^CRAI_HOST [A-Z0-9_]+=(PASS|MISSING|REVIEW_REQUIRED|MANUAL_REQUIRED|[0-9]+([.,][0-9]+)?)$'}).Count -ne 0){throw 'Unexpected or sensitive inventory output'}
if($code -eq 0 -and $output -notcontains 'CRAI_HOST LAB_PREREQUISITES=PASS'){throw 'Invalid status'}
if($code -eq 1 -and $output -notcontains 'CRAI_HOST LAB_PREREQUISITES=REVIEW_REQUIRED'){throw 'Invalid status'}
Write-Host 'CRAI_EVIDENCE T26_HOST_INVENTORY_FORMAT=PASS'
