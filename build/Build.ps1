$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot\.."
node scripts/check-discovery.mjs
if($LASTEXITCODE){throw 'Manifest'}
$m=Get-Content raptor.json -Raw -Encoding UTF8 | ConvertFrom-Json
$v=$m.version
$bin="$PWD\dist"
[void][IO.Directory]::CreateDirectory($bin)
$temp=[IO.Directory]::CreateDirectory("$PWD\.tmp\$([guid]::NewGuid())").FullName
$csc="$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$numeric=$v.Split('-')[0]
@"
using System.Reflection;
[assembly:AssemblyTitle("Raptor Luncher")]
[assembly:AssemblyCompany("RaptorZenith")]
[assembly:AssemblyVersion("$numeric.0")]
[assembly:AssemblyInformationalVersion("$v")]
"@ | Set-Content "$temp\Version.cs" -Encoding UTF8
$opts=@('/nologo','/platform:x64','/optimize+','/target:exe','/win32icon:assets\raptor\icon.ico','/r:System.Windows.Forms.dll')
$resources=foreach($name in 'Luncher.ps1','Profile.ps1','Cover.ps1','Detect.ps1','Stores.ps1','raptor.json'){"/resource:$name,$name"}
$zip,$portable,$setup=$m.distribution.packages.filename
& $csc @opts @resources "/out:$temp\RaptorLuncher.exe" "$temp\Version.cs" build\Portable.cs
if($LASTEXITCODE){throw 'Portable'}
Copy-Item "$temp\RaptorLuncher.exe" "$bin\$portable" -Force
& $csc @opts "/resource:$temp\RaptorLuncher.exe,portable" "/out:$bin\$setup" "$temp\Version.cs" build\Setup.cs
if($LASTEXITCODE){throw 'Setup'}
Copy-Item raptor.json,CHANGELOG.md -Destination $bin -Force
Compress-Archive -LiteralPath "$temp\RaptorLuncher.exe",'raptor.json','README.md','README.fr.md','LICENSE','CHANGELOG.md','docs/RAPTOR_HUB.md' -DestinationPath "$bin\$zip" -Force
$sums=foreach($name in @($zip,$portable,$setup,'raptor.json','CHANGELOG.md')){
 "$((Get-FileHash -LiteralPath "$bin\$name").Hash)  $name"
}
$sums | Set-Content "$bin\SHA256SUMS.txt" -Encoding ascii
