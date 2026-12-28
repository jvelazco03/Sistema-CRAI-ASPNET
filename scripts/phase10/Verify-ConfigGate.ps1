$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$test=Join-Path $PSScriptRoot 'Test-ProductionConfig.ps1'
$exe=(Get-Command powershell.exe -ErrorAction Stop).Source
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('crai-config-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try{
    $bad=Join-Path $root 'Gestion de biblotecas vFinal/Web.config'
    $badLog=& $exe -NoProfile -File $test -ConfigPath $bad
    if($LASTEXITCODE -ne 1 -or $badLog -notcontains 'CRAI_PREFLIGHT COOKIE_TLS=FAIL'){throw 'Development config must not pass production gate'}
    Write-Host 'CRAI_EVIDENCE T25_CONFIG_REJECT_DEV=PASS'
    $fixture=Join-Path $tmp 'Web.config'
    # Structural sample only: no actual encrypted secret or working key.
    @'
<configuration><connectionStrings configProtectionProvider="FixtureProvider"><EncryptedData xmlns="http://www.w3.org/2001/04/xmlenc#"/></connectionStrings>
<system.web><machineKey configProtectionProvider="FixtureProvider"><EncryptedData xmlns="http://www.w3.org/2001/04/xmlenc#"/></machineKey>
<httpCookies requireSSL="true" httpOnlyCookies="true"/><authentication mode="Forms"><forms requireSSL="true" cookieless="UseCookies"/></authentication>
<sessionState cookieless="UseCookies"/><customErrors mode="On"/><compilation debug="false"/></system.web></configuration>
'@ | Set-Content -LiteralPath $fixture -Encoding UTF8
    $goodLog=& $exe -NoProfile -File $test -ConfigPath $fixture
    if($LASTEXITCODE -ne 0 -or $goodLog -notcontains 'CRAI_PREFLIGHT RUNTIME_TLS=MANUAL_REQUIRED' -or @($goodLog|Where-Object {$_ -match '=PASS$'}).Count -ne 6){throw 'Structural config gate failed'}
    Write-Host 'CRAI_EVIDENCE T25_CONFIG_STRUCTURAL=PASS'
}finally{Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue}
