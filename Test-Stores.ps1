$ErrorActionPreference='Stop'
. "$PSScriptRoot\Stores.ps1"
$root=[IO.Directory]::CreateDirectory((Join-Path $env:TEMP ([guid]::NewGuid().ToString()))).FullName
$sets='epic','ubi','gog','ea','battle'
try{
 foreach($s in $sets){
  [void][IO.Directory]::CreateDirectory("$root\$s")
  [IO.File]::WriteAllText("$root\$s\game.exe",'')
 }
 $manifest=@{AppName='Demo';DisplayName='Epic Test';InstallLocation="$root\epic";LaunchExecutable='game.exe'}
 [IO.File]::WriteAllText("$root\demo.item",(ConvertTo-Json $manifest))
 $u=@{PSChildName='42';InstallDir="$root\ubi"}
 $g=@{PSChildName='100';path="$root\gog";exe='game.exe';gameName='GOG Test'}
 $programs=@(
 @{Publisher='Electronic Arts';DisplayName='EA Test';InstallLocation="$root\ea";DisplayIcon='"'+$root+'\ea\game.exe",0'},
 @{Publisher='Blizzard Entertainment';DisplayName='Battle Test';InstallLocation="$root\battle";DisplayIcon='game.exe'},
 @{Publisher='Blizzard Entertainment';DisplayName='Absent';InstallLocation="$root\absent"},
 @{Publisher='Electronic Arts';DisplayName='Duplicate';InstallLocation="$root\epic"}
 )
 $found=@{}
 Import-Stores $found $root $u $g $programs
 if($found.Count -ne 5 -or $found['Ubisoft Connect-42-game'].Uri -ne 'uplay://launch/42/0' -or !$found['Epic Games-Demo-game'].Uri){throw 'Detection'}
 foreach($record in $found.Values){
  if(!$record.Uri -and ![IO.File]::Exists($record.Exe)){throw 'Launch target'}
  $record.Platform
 }
}finally{
 foreach($s in $sets){[IO.File]::Delete("$root\$s\game.exe");[IO.Directory]::Delete("$root\$s")}
 [IO.File]::Delete("$root\demo.item");[IO.Directory]::Delete($root)
}
