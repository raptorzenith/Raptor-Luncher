param($path,$target,$title)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
function Key($s){($s.ToLowerInvariant() -replace '[^\p{L}\p{N}]','')}
$id=if($path -match '^steam-(\d+)$'){$Matches[1]}
if($path -match '^(.*\\steamapps)\\common\\([^\\]+)\\'){
 $folder=$Matches[2]
 $apps=$Matches[1]
 foreach($manifest in Get-ChildItem -LiteralPath $apps -Filter 'appmanifest_*.acf' -ErrorAction SilentlyContinue){
 $content=[IO.File]::ReadAllText($manifest.FullName)
 if($content -match '"installdir"\s+"([^"]+)"' -and $Matches[1] -eq $folder -and $manifest.BaseName -match '^appmanifest_(\d+)$'){$id=$Matches[1];break}
 }
}
if(!$id){
 $base=[IO.Path]::GetFileNameWithoutExtension($path) -replace '(?i)([-_ ]?(win64|shipping|x64|dx11|dx12|launcher))+$',''
 $product=if([IO.File]::Exists($path)){[Diagnostics.FileVersionInfo]::GetVersionInfo($path).ProductName}
 if($title){$base=$title;$product=$null;$folder=$null;if($title -match '^Les Sims™? 4$'){$base="The Sims 4"}}
 $seen=@{}
 foreach($q in @($folder,$product,$base)){
 if(!$q){continue}
 $q=($q -replace '[_-]',' ').Trim()
 $key=Key $q
 if(!$key -or $key -in 'game','start','setup','launcher','shipping','client','unrealengine' -or $seen[$key]){continue}
 $seen[$key]=$true
 $url='https://store.steampowered.com/api/storesearch/?term='+[uri]::EscapeDataString($q)+'&l=english&cc=FR'
 $results=Invoke-RestMethod $url -TimeoutSec 8
 foreach($entry in $results.items){
 if($entry.type -eq 'app' -and (Key $entry.name) -eq $key -and $entry.id -match '^\d+$'){$id=$entry.id;break}
 }
 if($id){break}
 }
}
if(!$id){return}
foreach($image in 'library_600x900','header'){
 try{
 $url="https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/$id/$image.jpg"
 $bytes=(Invoke-WebRequest -UseBasicParsing $url -TimeoutSec 10).Content
 $stream=[IO.MemoryStream]::new([byte[]]$bytes)
 try{
 $picture=[Drawing.Image]::FromStream($stream)
 $picture.Dispose()
 [IO.File]::WriteAllBytes($target,$bytes)
 return
 }finally{$stream.Dispose()}
 }catch{continue}
}


