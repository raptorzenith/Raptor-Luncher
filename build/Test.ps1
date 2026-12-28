$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot\.."
$m=Get-Content raptor.json -Raw -Encoding UTF8 | ConvertFrom-Json
$zip,$portable,$setup=$m.distribution.packages.filename
$setup="$PWD\dist\$setup"
$t=[IO.Directory]::CreateDirectory("$PWD\.tmp\test $([guid]::NewGuid())").FullName
function Run-Expected($code,$program,$arguments){
 $result=& $program @arguments
 if($LASTEXITCODE -ne $code){throw "$program $arguments returned $LASTEXITCODE"}
 return $result
}
$lines=Get-Content dist/SHA256SUMS.txt
if($lines.Count -ne 5){throw 'Checksum count'}
foreach($entry in $lines){
 if($entry -notmatch '^([A-F0-9]{64})  ([\w.-]+)$'){throw 'Invalid sum'}
 if((Get-FileHash -LiteralPath "dist\$($Matches[2])").Hash -ne $Matches[1]){throw 'SHA256'}
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive=[IO.Compression.ZipFile]::OpenRead("$PWD\dist\$zip")
try{
 $expected=@('RaptorLuncher.exe','raptor.json','README.md','README.fr.md','CHANGELOG.md','LICENSE','RAPTOR_HUB.md')
 if($archive.Entries.Count -ne $expected.Count -or (Compare-Object $expected $archive.Entries.FullName)){throw 'Invalid members'}
 foreach($f in $archive.Entries){if(!$f.Length -or $f.Length -gt 5MB){throw 'Size'}}
}finally{$archive.Dispose()}
Expand-Archive "dist\$zip" "$t\zip"
foreach($file in $expected){
 $src=switch($file){'RaptorLuncher.exe'{"dist\$portable"} 'RAPTOR_HUB.md'{'docs/RAPTOR_HUB.md'} default{$file}}
 if((Get-FileHash $src).Hash -ne (Get-FileHash "$t\zip\$file").Hash){throw $file}
}
$app="$t\zip\RaptorLuncher.exe"
if((Run-Expected 0 $app @('--version')) -ne $m.version){throw 'Version'}
$info=(Run-Expected 0 $app @('--raptor-info')) -join [Environment]::NewLine | ConvertFrom-Json
if($info.id -ne $m.id -or $info.version -ne $m.version){throw 'Info'}
Run-Expected 2 $app @('--bad')
Run-Expected 0 $app @('--check-health')
. .\Profile.ps1
$legacy="$t\legacy"
[void][IO.Directory]::CreateDirectory("$legacy\covers")
'old' | Set-Content "$legacy\library.txt"
'{}' | Set-Content "$legacy\covers.json"
'hidden' | Set-Content "$legacy\hidden.txt"
'cache' | Set-Content "$legacy\covers\demo.jpg"
$profilePath="$t\profile"
Initialize-Library $profilePath $legacy
if((Get-Content "$profilePath\data\library.txt") -ne 'old' -or !(Test-Path "$profilePath\cache\covers\demo.jpg")){throw 'Migration'}
'custom' | Set-Content "$profilePath\data\library.txt"
$dir="$t\install path"
Run-Expected 4 $setup @('--uninstall',$dir)
Run-Expected 0 $setup @('--install',$dir)
$installed="$dir\RaptorLuncher.exe"
if((Run-Expected 0 $installed @('--version')) -ne $m.version){throw 'Installed'}
# Simulate a previous release in the sandbox, never replace a real installation.
$fixture='using System; class Old { static int Main(string[] a){if(a[0]=="--version")Console.WriteLine("0.0.0-test.1");return 0;} }'
$fixture | Set-Content "$t\Old.cs" -Encoding ASCII
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo "/out:$t\Old.exe" "$t\Old.cs"
if($LASTEXITCODE){throw 'Fixture'}
Copy-Item "$t\Old.exe" $installed -Force
Run-Expected 0 $setup @('--install',$dir)
if(!(Test-Path "$installed.previous")){throw 'Backup'}
Run-Expected 0 $setup @('--rollback',$dir)
if((Run-Expected 0 $installed @('--version')) -ne '0.0.0-test.1'){throw 'Rollback version'}
Run-Expected 0 $setup @('--uninstall',$dir)
Initialize-Library $profilePath $legacy
if((Test-Path $installed) -or (Get-Content "$profilePath\data\library.txt") -ne 'custom' -or (Get-Content "$legacy\library.txt") -ne 'old'){throw 'Data'}
& .\Test-Stores.ps1
'OK portable, migration, setup, repair, rollback, uninstall, SHA256'
