# Static read-only gate for a PRIVATE staged Web.config. Never prints configuration values.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$ConfigPath)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$settings=New-Object System.Xml.XmlReaderSettings
$settings.DtdProcessing=[System.Xml.DtdProcessing]::Prohibit
$settings.XmlResolver=$null
$reader=[System.Xml.XmlReader]::Create((Resolve-Path -LiteralPath $ConfigPath).Path,$settings)
try{$doc=New-Object System.Xml.XmlDocument;$doc.XmlResolver=$null;$doc.Load($reader)}finally{$reader.Dispose()}
function Attr([string]$path,[string]$attribute){
    $n=$doc.SelectSingleNode($path)
    if($null -eq $n){return ''}
    return $n.GetAttribute($attribute)
}
$web='/configuration/system.web'
$results=[ordered]@{
    COOKIE_TLS=( (Attr "$web/httpCookies" 'requireSSL') -eq 'true' -and (Attr "$web/httpCookies" 'httpOnlyCookies') -eq 'true' )
    FORMS_TLS=( (Attr "$web/authentication/forms" 'requireSSL') -eq 'true' -and (Attr "$web/authentication/forms" 'cookieless') -eq 'UseCookies' )
    SESSION_COOKIE=( (Attr "$web/sessionState" 'cookieless') -eq 'UseCookies' )
    ERRORS=( (Attr "$web/customErrors" 'mode') -eq 'On' -and (Attr "$web/compilation" 'debug') -eq 'false' )
    CONNECTION_PROTECTED=( (Attr '/configuration/connectionStrings' 'configProtectionProvider') -ne '' -and $null -ne $doc.SelectSingleNode("/configuration/connectionStrings/*[local-name()='EncryptedData']") -and $null -eq $doc.SelectSingleNode('/configuration/connectionStrings/add') )
    MACHINEKEY_PROTECTED=( (Attr "$web/machineKey" 'configProtectionProvider') -ne '' -and $null -ne $doc.SelectSingleNode("$web/machineKey/*[local-name()='EncryptedData']") )
}
foreach($name in $results.Keys){Write-Output ("CRAI_PREFLIGHT {0}={1}" -f $name,$(if($results[$name]){'PASS'}else{'FAIL'}))}
Write-Output 'CRAI_PREFLIGHT RUNTIME_TLS=MANUAL_REQUIRED'
Write-Output 'CRAI_PREFLIGHT SQL_CERTIFICATE=MANUAL_REQUIRED'
Write-Output 'CRAI_PREFLIGHT KEY_SHARING_AND_ACL=MANUAL_REQUIRED'
Write-Output 'CRAI_PREFLIGHT DEPLOYMENT_AUTHORIZATION=MANUAL_REQUIRED'
if($results.Values -contains $false){exit 1}
exit 0
