function Register-Title($catalog,$platform,$title,$dir,$exe,$uri,$identifier){
 if(!$dir -or $dir -notmatch '^[A-Z]:[\\/]' -or ![IO.Directory]::Exists($dir)){return}
 $dir=[IO.Path]::GetFullPath($dir).TrimEnd('\')
 if(!$title){$title=[IO.Path]::GetFileName($dir)}
 if($title -match '^(Battle\.net|EA app|EA Desktop|Origin|Ubisoft Connect|GOG Galaxy|Epic Games Launcher|Blizzard App)$'){return}
 foreach($record in $catalog.Values){
  if($record.Folder -eq $dir -or $record.Name -eq $title){return}
 }
 $target=$null
 foreach($candidate in @($exe,"$dir\$title Launcher.exe","$dir\$title.exe")){
  if(!$candidate){continue}
  $candidate=($candidate -replace ',\s*-?\d+$','').Trim('"')
  if(![IO.Path]::IsPathRooted($candidate)){$candidate="$dir\$candidate"}
  if($candidate -notmatch '\.exe$' -or $candidate -match '(unins|setup|cleanup|touchup|crashreport|redist|updater)'){continue}
  if([IO.File]::Exists($candidate) -and [IO.Path]::GetFullPath($candidate).StartsWith("$dir\",[StringComparison]::OrdinalIgnoreCase)){$target=$candidate;break}
 }
 if(!$target){
  $choices=@(Get-ChildItem -LiteralPath $dir -File -Filter *.exe -ErrorAction SilentlyContinue | Where-Object Name -NotMatch 'unins|setup|cleanup|touchup|crash|redist|updat|helper|repair|service|support|install|report|anticheat')
  if($choices.Count -eq 1){$target=$choices[0].FullName}
 }
 if(!$target -and (!$uri -or !(Get-ChildItem -LiteralPath $dir -Filter *.exe -File -Recurse -Depth 3 -ErrorAction SilentlyContinue | Where-Object Name -NotMatch 'unins|setup|cleanup|touchup|crash|redist|updat|install' | Select-Object -First 1))){return}
 if(!$identifier){$identifier=$title}
 $key=$platform+'-'+$identifier+'-game'
 $catalog[$key]=@{Platform=$platform;Name=$title;Folder=$dir;Image="$dir\cover.jpg";Exe=$target;Uri=$uri}
}
function Import-Stores($catalog,$epicDir,$ubi,$gog,$programs){
 foreach($file in Get-ChildItem -LiteralPath $epicDir -Filter *.item -File -ErrorAction SilentlyContinue){
  try{$m=ConvertFrom-Json ([IO.File]::ReadAllText($file.FullName)) -ErrorAction Stop}catch{continue}
  if($m.bIsIncompleteInstall -or $m.bIsExecutable -eq $false -or !$m.LaunchExecutable -or $m.AppName -notmatch '^[\w.-]+$' -or ($m.MainGameAppName -and $m.MainGameAppName -ne $m.AppName)){continue}
  if(![IO.File]::Exists("$($m.InstallLocation)\$($m.LaunchExecutable)")){continue}
  Register-Title $catalog 'Epic Games' $m.DisplayName $m.InstallLocation $m.LaunchExecutable "com.epicgames.launcher://apps/$($m.AppName)?action=launch&silent=true" $m.AppName
 }
 foreach($u in $ubi){
  if($u.PSChildName -match '^\d+$'){
   Register-Title $catalog 'Ubisoft Connect' $u.DisplayName $u.InstallDir $null "uplay://launch/$($u.PSChildName)/0" $u.PSChildName
  }
 }
 foreach($g in $gog){
  if($g.gameID -and $g.gameID -ne $g.PSChildName){continue}
  Register-Title $catalog 'GOG' $g.gameName $g.path $g.exe $null $g.PSChildName
 }
 foreach($p in $programs){
  if(!$p.InstallLocation -or $p.PSChildName -like 'Steam App *'){continue}
  $dir=$p.InstallLocation
  if($p.PSChildName -match '^Uplay Install (\d+)$'){
   Register-Title $catalog 'Ubisoft Connect' $p.DisplayName $dir $p.DisplayIcon "uplay://launch/$($Matches[1])/0" $Matches[1]
  }elseif($p.Publisher -match 'Blizzard' -or [IO.File]::Exists("$dir\.build.info")){
   Register-Title $catalog 'Battle.net' $p.DisplayName $dir $p.DisplayIcon
  }elseif($p.Publisher -match 'Electronic Arts|^EA Games' -or $dir -match '\\(EA Games|Origin Games)\\'){
   Register-Title $catalog 'EA app' $p.DisplayName $dir $p.DisplayIcon
  }elseif($p.PSChildName -match '^\d+_is1$' -and $p.InstallSource -match 'GOG'){
   Register-Title $catalog 'GOG' $p.DisplayName $dir $p.DisplayIcon
  }
 }
}
function Find-Stores($catalog){
 $bases=@('HKLM:\SOFTWARE\WOW6432Node','HKLM:\SOFTWARE','HKCU:\SOFTWARE')
 $ubi=foreach($base in $bases){Get-ItemProperty "$base\Ubisoft\Launcher\Installs\*" -ErrorAction SilentlyContinue}
 $gog=foreach($base in $bases){Get-ItemProperty "$base\GOG.com\Games\*" -ErrorAction SilentlyContinue}
 $programs=foreach($base in $bases){Get-ItemProperty "$base\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue}
 Import-Stores $catalog "$env:ProgramData\Epic\EpicGamesLauncher\Data\Manifests" $ubi $gog $programs
 foreach($base in $bases){
  foreach($b in Get-ItemProperty "$base\Blizzard Entertainment\*" -ErrorAction SilentlyContinue){
   if($b.InstallPath){Register-Title $catalog 'Battle.net' $b.PSChildName $b.InstallPath $b.GamePath}
  }
 }
}

