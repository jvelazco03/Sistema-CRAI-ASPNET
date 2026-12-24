# Dot-sourced only within disposable regression; all credentials generated in memory.
$stage='T03_ACCOUNT_RECOVERY'
$oldPassword=[guid]::NewGuid().ToString('N')
$newPassword=[guid]::NewGuid().ToString('N')
Sql-Exec $conn "INSERT INTO tb_usuario(NombreUsuario,Clave,IdRol) VALUES ('crai_reset',@p,2),('crai_throttle',@t,2)" @{'@p'=(New-PasswordHash $oldPassword);'@t'=(New-PasswordHash $oldPassword)}
$resetId=[int](Sql-Scalar $conn "SELECT IdUsuario FROM tb_usuario WHERE NombreUsuario='crai_reset'")
function Login-Fixture([string]$name,[string]$secret,$webSession,[string]$pageToken){
    Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -WebSession $webSession -Method Post -Body @{Usuario=$name;Password=$secret;__RequestVerificationToken=$pageToken} -TimeoutSec 30
}
$rp=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable oldSession -TimeoutSec 20
$oldReply=Login-Fixture 'crai_reset' $oldPassword $oldSession (Get-Token $rp.Content)
if(@($oldSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -eq 0){throw 'Initial login failed'}
$secure=ConvertTo-SecureString $newPassword -AsPlainText -Force
$resetScript=Join-Path $PSScriptRoot 'Reset-CraiAccount.ps1'
$unauthorized=$false
try{& $resetScript -ConnectionString $conn -UserId $resetId -Ticket 'CI-SYNTHETIC' -NewPassword $secure -ConfirmPassword $secure | Out-Null}catch{$unauthorized=$true}
if(-not $unauthorized){throw 'Reset accepted without identity verification'}
$output=& $resetScript -ConnectionString $conn -UserId $resetId -Ticket 'CI-SYNTHETIC' -IdentityVerified -NewPassword $secure -ConfirmPassword $secure
if($output -ne 'RESET_OK'){throw 'Recovery operation failed'}
$stale=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $oldSession -TimeoutSec 20
if($stale.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Stale session still authorized'}
Report 'T07_RESET_REVOKES_SESSION' 'PASS'
$rp=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable resetSession -TimeoutSec 20
$oldReply=Login-Fixture 'crai_reset' $oldPassword $resetSession (Get-Token $rp.Content)
if(@($resetSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'Old password accepted'}
$newReply=Login-Fixture 'crai_reset' $newPassword $resetSession (Get-Token $oldReply.Content)
if(@($resetSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -eq 0){throw 'New password rejected'}
Report $stage 'PASS'
$stage='T07_ROLE_CHANGE_REVOKES_SESSION'
Sql-Exec $conn "UPDATE tb_usuario SET IdRol=1 WHERE IdUsuario=$resetId"
$stale=Invoke-WebRequest "$base/Libro/Index" -UseBasicParsing -WebSession $resetSession -TimeoutSec 20
if($stale.BaseResponse.ResponseUri.AbsolutePath -notmatch '/Usuario/Login'){throw 'Changed role session remained authorized'}
Report $stage 'PASS'
$stage='T03_LOGIN_THROTTLE'
$tp=Invoke-WebRequest "$base/Usuario/Login" -UseBasicParsing -SessionVariable throttleSession -TimeoutSec 20
$incorrect=[guid]::NewGuid().ToString('N')
for($i=0;$i -lt 5;$i++){
 $tp=Login-Fixture 'crai_throttle' $incorrect $throttleSession (Get-Token $tp.Content)
 if($tp.StatusCode -ne 200 -or @($throttleSession.Cookies.GetCookies([uri]$base)|Where-Object Name -eq '.ASPXAUTH').Count -ne 0){throw 'Unexpected throttle fixture response'}
}
Expect-Status "$base/Usuario/Login" $throttleSession @{Usuario=' CRAI_THROTTLE ';Password=$oldPassword;__RequestVerificationToken=(Get-Token $tp.Content)} 429
Report $stage 'PASS'
