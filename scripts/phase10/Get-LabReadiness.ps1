# Read-only Windows inventory. No installs, service starts, network, credential reads or config writes.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
if($env:OS -ne 'Windows_NT'){Write-Output 'CRAI_HOST PLATFORM=UNSUPPORTED';exit 2}
$checks=[ordered]@{}
function Mark([string]$name,[bool]$ok){$checks[$name]=$ok;Write-Output ("CRAI_HOST {0}={1}" -f $name,$(if($ok){'PASS'}else{'MISSING'}))}
function Exists-Command([string]$name){return ($null -ne (Get-Command $name -ErrorAction SilentlyContinue))}
function Exists-File([string]$path){return (Test-Path -LiteralPath $path -PathType Leaf)}
$pf86=${env:ProgramFiles(x86)}
$pf=$env:ProgramFiles
Write-Output ("CRAI_HOST WINDOWS_BUILD="+[Environment]::OSVersion.Version.Build)
try{
 $os=Get-CimInstance Win32_OperatingSystem
 $disk=Get-CimInstance Win32_LogicalDisk -Filter ("DeviceID='"+$env:SystemDrive+"'")
 Write-Output ("CRAI_HOST RAM_GIB="+[math]::Round($os.TotalVisibleMemorySize/1MB,1))
 Write-Output ("CRAI_HOST SYSTEM_FREE_GIB="+[math]::Round($disk.FreeSpace/1GB,1))
}catch{Write-Output 'CRAI_HOST CAPACITY=MANUAL_REQUIRED'}
Mark 'GIT' (Exists-Command 'git.exe')
Mark 'NUGET' (Exists-Command 'nuget.exe')
Mark 'NODE' (Exists-Command 'node.exe')
Mark 'NPM' (Exists-Command 'npm.cmd')
$vswhere=Join-Path $pf86 'Microsoft Visual Studio/Installer/vswhere.exe'
$msbuild=$false
if(Exists-File $vswhere){
 $vs=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -property installationPath | Select-Object -First 1
 if($vs){$msbuild=Exists-File (Join-Path $vs 'MSBuild/Current/Bin/MSBuild.exe')}
}
Mark 'MSBUILD' $msbuild
Mark 'NET48_TARGETING_PACK' (Exists-File (Join-Path $pf86 'Reference Assemblies/Microsoft/Framework/.NETFramework/v4.8/mscorlib.dll'))
Mark 'FRAMEWORK_COMPILER' (Exists-File (Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'))
$net=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release -ErrorAction SilentlyContinue
Mark 'NET48_RUNTIME' ($null -ne $net -and $net.Release -ge 528040)
$db=Exists-Command 'SqlLocalDB.exe'
if(-not $db){$sqlRoot=Join-Path $pf 'Microsoft SQL Server';if(Test-Path $sqlRoot){$db=$null -ne (Get-ChildItem $sqlRoot -Filter SqlLocalDB.exe -Recurse -ErrorAction SilentlyContinue|Select-Object -First 1)}}
Mark 'LOCALDB' $db
Mark 'IIS_EXPRESS' ((Exists-File (Join-Path $pf 'IIS Express/iisexpress.exe')) -or (Exists-File (Join-Path $pf86 'IIS Express/iisexpress.exe')))
Mark 'EDGE' ((Exists-File (Join-Path $pf86 'Microsoft/Edge/Application/msedge.exe')) -or (Exists-File (Join-Path $pf 'Microsoft/Edge/Application/msedge.exe')))
$state=Get-Service aspnet_state -ErrorAction SilentlyContinue
Mark 'STATE_SERVICE' ($null -ne $state)
$admin=([Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Mark 'STATE_SERVICE_PERMISSION' ($null -ne $state -and ($state.Status -eq 'Running' -or $admin))
try{
 $ports=@(Get-NetTCPConnection -State Listen -ErrorAction Stop | Where-Object {$_.LocalPort -in 54821,54822})
 Mark 'LAB_PORTS_FREE' ($ports.Count -eq 0)
}catch{Mark 'LAB_PORTS_FREE' $false}
$missing=@($checks.Keys | Where-Object {-not $checks[$_]})
Write-Output ("CRAI_HOST CHECKS="+$checks.Count)
Write-Output ("CRAI_HOST MISSING_COUNT="+$missing.Count)
if($missing.Count -eq 0){Write-Output 'CRAI_HOST LAB_PREREQUISITES=PASS';exit 0}
Write-Output 'CRAI_HOST LAB_PREREQUISITES=REVIEW_REQUIRED';exit 1
