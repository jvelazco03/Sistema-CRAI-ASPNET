# Privileged offline operation; no public endpoint. Verify identity through approved independent process first.
[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$ConnectionString,
 [Parameter(Mandatory=$true)][ValidateRange(1,2147483647)][int]$UserId,
 [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_-]{3,64}$')][string]$Ticket,
 [switch]$IdentityVerified,
 [Security.SecureString]$NewPassword,
 [Security.SecureString]$ConfirmPassword
)
$ErrorActionPreference='Stop'
if(-not $IdentityVerified){throw 'Independent identity verification and private ticket required.'}
$builder=[Data.SqlClient.SqlConnectionStringBuilder]::new($ConnectionString)
if(-not $builder.IntegratedSecurity -or $builder.Password -or $builder.UserID -or -not $builder.InitialCatalog -or $builder.InitialCatalog -in @('master','model','msdb','tempdb')){throw 'Use explicit application database and authorized integrated identity.'}
if(-not $NewPassword){$NewPassword=Read-Host 'Nueva clave (15-256 caracteres)' -AsSecureString}
if(-not $ConfirmPassword){$ConfirmPassword=Read-Host 'Confirme nueva clave' -AsSecureString}
$a=[IntPtr]::Zero;$b=[IntPtr]::Zero;$password=$null;$confirm=$null;$cn=$null
try{
 $a=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($NewPassword)
 $b=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($ConfirmPassword)
 $password=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($a)
 $confirm=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($b)
 if($password.Length -lt 15 -or $password.Length -gt 256 -or -not [string]::Equals($password,$confirm,[StringComparison]::Ordinal)){throw 'Password length or confirmation invalid.'}
 $salt=New-Object byte[] 16
 $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
 try{$rng.GetBytes($salt)}finally{$rng.Dispose()}
 $kdf=[Security.Cryptography.Rfc2898DeriveBytes]::new($password,$salt,600000,[Security.Cryptography.HashAlgorithmName]::SHA256)
 try{$hash='pbkdf2-sha256$600000$'+[Convert]::ToBase64String($salt)+'$'+[Convert]::ToBase64String($kdf.GetBytes(32))}finally{$kdf.Dispose()}
 $cn=[Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
 $cn.Open()
 $cmd=$cn.CreateCommand()
 $cmd.CommandText='UPDATE tb_usuario SET Clave=@hash WHERE IdUsuario=@id AND Activo=1'
 [void]$cmd.Parameters.Add('@hash',[Data.SqlDbType]::VarChar,100);$cmd.Parameters['@hash'].Value=$hash
 [void]$cmd.Parameters.Add('@id',[Data.SqlDbType]::Int);$cmd.Parameters['@id'].Value=$UserId
 if($cmd.ExecuteNonQuery() -ne 1){throw 'No active account updated.'}
 Write-Output 'RESET_OK'
}finally{
 if($cn){$cn.Dispose()}
 if($a -ne [IntPtr]::Zero){[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($a)}
 if($b -ne [IntPtr]::Zero){[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b)}
 $password=$null;$confirm=$null;$hash=$null
}
