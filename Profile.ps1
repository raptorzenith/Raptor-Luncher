function Initialize-Library($base,$legacy){
 $data=[IO.Directory]::CreateDirectory("$base\data").FullName
 $cacheDir=[IO.Directory]::CreateDirectory("$base\cache\covers").FullName
 $marker="$base\migration-v1"
 if(![IO.File]::Exists($marker)){
  $imported=$false
  foreach($name in 'library.txt','hidden.txt','covers.json'){
   if([IO.File]::Exists("$legacy\$name")){
    $imported=$true
    if(![IO.File]::Exists("$data\$name")){
     $stage="$data\$([guid]::NewGuid()).tmp"
     [IO.File]::Copy("$legacy\$name",$stage)
     [IO.File]::Move($stage,"$data\$name")
    }
   }
  }
  if([IO.Directory]::Exists("$legacy\covers")){
   foreach($image in [IO.Directory]::GetFiles("$legacy\covers",'*.jpg')){
    $dest=Join-Path $cacheDir ([IO.Path]::GetFileName($image))
    if(![IO.File]::Exists($dest)){[IO.File]::Copy($image,$dest)}
   }
  }
  if($imported){[IO.File]::WriteAllText($marker,'1')}
 }
}
