. "$PSScriptRoot\Stores.ps1"
function Get-InstalledGames {
 $ErrorActionPreference='SilentlyContinue'
 $homeSteam=(Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath
 if(!$homeSteam){$homeSteam=(Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam').InstallPath}
 if(!$homeSteam){$homeSteam="${env:ProgramFiles(x86)}\Steam"}
 $roots=@($homeSteam)
 foreach($line in Get-Content -LiteralPath "$homeSteam\steamapps\libraryfolders.vdf" -Encoding UTF8){
  if($line -match '"path"\s+"([A-Z]:\\[^"]+)"'){$roots+=$Matches[1].Replace('\\','\')}
 }
 $drives=@([IO.DriveInfo]::GetDrives() | Where-Object {$_.DriveType -eq 'Fixed' -and $_.IsReady})
 foreach($drive in $drives){$roots+="$($drive.Name)SteamLibrary"}
 $found=@{}
 foreach($dir in ($roots | Select-Object -Unique)){
  foreach($m in Get-ChildItem -LiteralPath "$dir\steamapps" -Filter 'appmanifest_*.acf' -File){
   if($m.BaseName -notmatch '^appmanifest_(\d+)$'){continue}
   $id=$Matches[1]
   if($id -eq '228980' -or $found.ContainsKey("steam-$id")){continue}
   try{$acf=[IO.File]::ReadAllText($m.FullName)}catch{continue}
   if($acf -notmatch '"StateFlags"\s+"(\d+)"' -or !([int64]$Matches[1] -band 4)){continue}
   if($acf -notmatch '"installdir"\s+"([^"\\/]+)"'){continue}
   $location="$dir\steamapps\common\$($Matches[1])"
   if(![IO.Directory]::Exists($location) -or $acf -notmatch '"name"\s+"([^"]+)"'){continue}
   $title=$Matches[1]
   $image=Get-ChildItem -LiteralPath "$homeSteam\appcache\librarycache\$id" -Recurse -Filter library_capsule.jpg -File | Select-Object -First 1 -ExpandProperty FullName
   $found["steam-$id"]=@{Name=$title;Folder=$location.Replace('/','\');Image=$image;Platform='Steam'}
  }
 }
 $apps=Get-StartApps
 foreach($drive in $drives){
  foreach($folder in Get-ChildItem -LiteralPath "$($drive.Name)XboxGames" -Directory){
   if($folder.Name -match 'Launcher$'){continue}
   $manifest="$($folder.FullName)\Content\appxmanifest.xml"
   if(![IO.File]::Exists($manifest)){continue}
   try{$xml=[xml][IO.File]::ReadAllText($manifest)}catch{continue}
   $identity=$xml.Package.Identity.Name
   if(!$identity){continue}
   $app=$apps | Where-Object {$_.AppID.StartsWith($identity+'_',[StringComparison]::OrdinalIgnoreCase)} | Select-Object -First 1
   if($app -and $app.AppID -match '^[\w.\-]+![\w.\-]+$'){
    $found["xbox-$($app.AppID)"]=@{Name=$app.Name;Folder=$folder.FullName;Image="$($folder.FullName)\Content\LargeLogo.png";Platform='Xbox'}
   }
  }
 }
 Find-Stores $found
 return $found
}

