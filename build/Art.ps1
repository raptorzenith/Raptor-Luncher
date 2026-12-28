$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationCore,WindowsBase,PresentationFramework
$path='M0,1 L35,1 21,14 32,30 20,30 10,14 21,8 4,8 Z M2,13 L10,22 2,31 Z'
$dest="$PWD\assets\raptor"
"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 48 48'><rect width='48' height='48' rx='10' fill='#101725'/><path transform='translate(7 8)' fill='#65F2CC' d='$path'/></svg>" | Set-Content "$dest\icon.svg" -Encoding utf8
function Draw-Brand($file,$w,$h,$size,$x,$y){
 $v=[Windows.Media.DrawingVisual]::new()
 $dc=$v.RenderOpen()
 $dc.DrawRectangle([Windows.Media.LinearGradientBrush]::new([Windows.Media.Color]'#0C101A',[Windows.Media.Color]'#203149',30.0),$null,[Windows.Rect]::new(0,0,$w,$h))
 $dc.PushTransform([Windows.Media.TranslateTransform]::new($x,$y))
 $dc.PushTransform([Windows.Media.ScaleTransform]::new($size/35,$size/35))
 $dc.DrawGeometry('#65F2CC',$null,[Windows.Media.Geometry]::Parse($path))
 $dc.Pop();$dc.Pop()
 if($file -ne 'icon'){
  $wide=$w -gt $h
  foreach($label in 'RAPTOR','Luncher'){
   $a=$label -eq 'RAPTOR'
   $font=if($a){'Segoe UI Black'}else{'Segoe UI Light'}
   $color=if($a){'#FFFFFF'}else{'#A1B0CA'}
   $pt=if($wide){148}else{88}
   $tx=[Windows.Media.FormattedText]::new($label,[cultureinfo]::InvariantCulture,'LeftToRight',[Windows.Media.Typeface]::new($font),$pt,$color,1.0)
   $left=if(!$wide){($w-$tx.Width)/2}elseif($a){520}else{1190}
   $top=if($wide){195}elseif($a){430}else{536}
   $dc.DrawText($tx,[Windows.Point]::new($left,$top))
  }
 }
 $dc.Close()
 $bmp=[Windows.Media.Imaging.RenderTargetBitmap]::new($w,$h,96,96,[Windows.Media.PixelFormats]::Pbgra32)
 $bmp.Render($v)
 $enc=[Windows.Media.Imaging.PngBitmapEncoder]::new()
 $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
 $s=[IO.File]::Create("$dest\$file.png")
 try{$enc.Save($s)}finally{$s.Dispose()}
}
Draw-Brand icon 512 512 372 74 85
Draw-Brand banner 1920 600 295 140 166
Draw-Brand cover 600 800 260 170 130
Draw-Brand small 256 256 186 37 43
$png=[IO.File]::ReadAllBytes("$dest\small.png")
$writer=[IO.BinaryWriter]::new([IO.File]::Create("$dest\icon.ico"))
$writer.Write([byte[]](0,0,1,0,1,0,0,0,0,0,1,0,32,0))
$writer.Write([int]$png.Length);$writer.Write([int]22);$writer.Write($png);$writer.Close()
[IO.File]::Delete("$dest\small.png")
