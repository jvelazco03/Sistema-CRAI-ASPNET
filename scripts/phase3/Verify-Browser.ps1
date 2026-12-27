$stage='T17_BROWSER'
$npm=(Get-Command npm.cmd -ErrorAction Stop).Source
$node=(Get-Command node.exe -ErrorAction Stop).Source
$pw=Join-Path $logDir 'playwright'
New-Item -ItemType Directory $pw | Out-Null
Exec-Checked $npm @('install','--prefix',$pw,'--ignore-scripts','--no-audit','--no-fund','--save-exact','playwright-core@1.66.1') 'playwright-install.log'
$env:CRAI_PLAYWRIGHT_DIR=Join-Path $pw 'node_modules/playwright-core'
$env:CRAI_TEST_BASE=$base
$env:CRAI_TEST_PASSWORD=$pwd
try{
  $browserLog=Join-Path $logDir 'browser.log'
  & $node (Join-Path $PSScriptRoot 'Verify-Browser.cjs') *> $browserLog
  $code=$LASTEXITCODE
  Get-Content $browserLog | Where-Object {$_ -match '^CRAI_EVIDENCE (T17_BROWSER|T21_CATALOG)_(DESKTOP|MOBILE)=PASS$'} | ForEach-Object {Write-Host $_}
  if($code -ne 0){throw 'Browser verification failed'}
  . (Join-Path $root 'scripts/phase5/Verify-Quality.ps1')
  if($env:CRAI_PORTFOLIO_CAPTURE -eq '1'){
    . (Join-Path $root 'scripts/phase6/Verify-Portfolio.ps1')
  }
}finally{
  Remove-Item Env:CRAI_PLAYWRIGHT_DIR,Env:CRAI_TEST_BASE,Env:CRAI_TEST_PASSWORD -ErrorAction SilentlyContinue
}
Report 'T17_BROWSER' 'PASS'
