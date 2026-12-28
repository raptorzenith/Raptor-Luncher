param([switch]$Test,[switch]$Check,[switch]$Health,[string]$Capture)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$manifest=ConvertFrom-Json ([IO.File]::ReadAllText("$PSScriptRoot\raptor.json"))
if($manifest.id -ne 'raptor-luncher' -or $manifest.schemaVersion -ne '1.0'){throw 'Manifeste incompatible'}
. "$PSScriptRoot\Profile.ps1"
$base=Join-Path $env:LOCALAPPDATA 'Raptor\raptor-luncher'
$root=Join-Path $base data
$cache=Join-Path $base 'cache\covers'
if($Test -or $Check){
 $root=Join-Path $env:TEMP ([guid]::NewGuid().ToString())
 $cache=[IO.Directory]::CreateDirectory((Join-Path $root covers)).FullName
}elseif($Health -or $Capture){
 $root=Join-Path $env:TEMP ([guid]::NewGuid().ToString())
}else{
 $legacy=if($env:RAPTOR_LEGACY){$env:RAPTOR_LEGACY}else{$PSScriptRoot}
 Initialize-Library $base $legacy
}
$file=Join-Path $root library.txt
$art=Join-Path $root covers.json
$games=@()
$manual=@{}
if([IO.File]::Exists($file)){$games=@([IO.File]::ReadAllLines($file) | Where-Object {$_ -match '\.exe$'} | Select-Object -Unique)}
if([IO.File]::Exists($art)){
 $json=ConvertFrom-Json ([IO.File]::ReadAllText($art))
 foreach($p in $json.psobject.Properties){$manual[$p.Name]=$p.Value}
}
. "$PSScriptRoot\Detect.ps1"
$installed=@{}
$hiddenFile=Join-Path $root hidden.txt
$hidden=@()
if([IO.File]::Exists($hiddenFile)){$hidden=@([IO.File]::ReadAllLines($hiddenFile))}
function Game-Key($path){
 foreach($key in $script:installed.Keys){
  if($path.StartsWith($script:installed[$key].Folder+'\',[StringComparison]::OrdinalIgnoreCase)){return $key}
 }
 return $path
}
function Refresh-Games {
 $script:games=@($script:games | Where-Object {$_ -match '\.exe$'})
 $existing=@($script:games | ForEach-Object {Game-Key $_})
 foreach($key in ($script:installed.Keys | Sort-Object {$script:installed[$_].Name})){
  if($key -notin $existing -and $key -notin $script:hidden){$script:games+=$key}
 }
}
function Save-Library {
 [IO.File]::WriteAllLines($hiddenFile,[string[]]$script:hidden)
 [IO.File]::WriteAllLines($file,[string[]]@($script:games | Where-Object {$_ -match '\.exe$'}))
 [IO.File]::WriteAllText($art,(ConvertTo-Json -InputObject $manual))
}
function Cache-Path($path){
 $hash=[Security.Cryptography.SHA256]::Create()
 try{Join-Path $cache ([BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($path.ToLowerInvariant())))+'.jpg')}finally{$hash.Dispose()}
}
function Find-Image($path){
 if($manual.ContainsKey($path) -and [IO.File]::Exists($manual[$path])){return $manual[$path]}
 if($installed.ContainsKey($path)){
  if([IO.File]::Exists($installed[$path].Image)){return $installed[$path].Image}
  $dest=Cache-Path $path
  if([IO.File]::Exists($dest)){return $dest}
  return
 }
 foreach($suffix in '.jpg','.png','.jpeg'){
 foreach($candidate in [IO.Path]::ChangeExtension($path,$suffix),(Join-Path ([IO.Path]::GetDirectoryName($path)) ("cover"+$suffix))){
 if([IO.File]::Exists($candidate)){return $candidate}
 }}
 $dest=Cache-Path $path
 if([IO.File]::Exists($dest)){return $dest}
}
function View($xml){[Windows.Markup.XamlReader]::Parse($xml)}
$win=View @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="Raptor Luncher" Width="1060" Height="740" MinWidth="590" MinHeight="460" WindowStartupLocation="CenterScreen" Background="#0C101A" Foreground="White" FontFamily="Segoe UI">
<Window.Resources>
<Style TargetType="Button"><Setter Property="Background" Value="#283349"/><Setter Property="Foreground" Value="White"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Padding" Value="15,10"/><Setter Property="FontWeight" Value="SemiBold"/>
<Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Name="box" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="box" Property="Opacity" Value=".75"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter></Style>
</Window.Resources>
<DockPanel><Border DockPanel.Dock="Top" Background="#151C2B" Padding="30,20">
<DockPanel><Button DockPanel.Dock="Right" Name="AddGame" Background="#65F2CC" Foreground="#09251F" FontSize="14" Content="＋  Ajouter un jeu"/><Button DockPanel.Dock="Right" Name="Scan" Margin="0,0,10,0" Content="↻  Détecter"/>
<StackPanel Orientation="Horizontal"><Path Fill="#65F2CC" Data="M0,1 L35,1 21,14 32,30 20,30 10,14 21,8 4,8 Z M2,13 L10,22 2,31 Z"/><TextBlock Margin="12,0" VerticalAlignment="Center" FontSize="19" FontWeight="Bold">RAPTOR <Run Foreground="#95A4BE" FontWeight="Normal">Luncher</Run></TextBlock></StackPanel></DockPanel></Border>
<StackPanel DockPanel.Dock="Top" Margin="30,22,30,10"><TextBlock FontSize="30" FontWeight="Bold">Ma bibliothèque</TextBlock>
<TextBlock Name="Info" TextWrapping="Wrap" Foreground="#A1B0CA" Margin="0,6" FontSize="14"/></StackPanel>
<ScrollViewer VerticalScrollBarVisibility="Auto"><WrapPanel Margin="20,0" Name="Cards"/></ScrollViewer></DockPanel></Window>
'@
$cards=$win.FindName('Cards')
$queue=[Collections.Queue]::new()
$attempted=@{}
$worker=$null
function Show-Games {
 $cards.Children.Clear()
 $demo=$script:games.Count -eq 0
 $win.FindName('Info').Text=if($demo){'Aperçu avec des jeux fictifs  •  Ajoute ton premier jeu pour créer ta collection.'}else{"$($script:games.Count) jeux  •  Clique sur une jaquette pour la remplacer."}
 $items=if($demo){'SOLSTICE','NEON  /  84','NORTHBOUND'}else{$script:games}
 $i=0
 foreach($item in $items){
 $n=$i++ % 3
 $top=('#192047','#170D44','#092636')[$n]
 $bottom=('#FF9255','#EE3488','#51DBBF')[$n]
 $sun=('#FFDC8B','#FF77BE','#C6FFEB')[$n]
 $scene=@(
 '<Path Fill="#87495F" Data="M0,195 L40,158 70,175 136,114 221,201 300,143 300,380 0,380Z"/><Path Fill="#392641" Data="M0,155 L90,207 150,233 232,185 300,162 300,380 0,380Z"/><Path Fill="#171A32" Data="M0,188 L126,254 300,200 300,380 0,380Z"/><Path Fill="#FFAA67" Data="M145,239 L180,249 124,268 204,305 88,305 112,268 171,249Z"/>',
 '<Path Fill="#201644" Data="M0,230 V92 H23 V180 H41 V120 H50 V103 H55 V120 H68 V196 H87 V157 H104 V213 H182 V172 H205 V142 H230 V182 H245 V88 H282 V130 H300 V380 H0Z"/><Path Stroke="#37E9FC" StrokeThickness="3" Data="M12,105 V207 M52,130 V160 M254,95 V202 M266,95 V202 M0,310 L142,220 M300,310 L158,220"/><Path Stroke="#FF4CB2" StrokeThickness="3" Data="M0,235 H300 M0,252 H300 M0,282 H300 M68,310 L147,220 232,310"/>',
 '<Path Fill="#357884" Data="M0,210 L76,95 110,144 185,57 300,200 V380 H0Z"/><Path Fill="#B7EFE5" Data="M110,144 L185,57 237,122 193,96 183,117 170,100Z M40,149 L76,95 101,132 73,119Z"/><Path Fill="#123B48" Data="M0,151 L142,236 300,133 V380 H0Z"/><Path Fill="#092333" Data="M0,265 L32,126 66,265 H50 L82,170 112,265 H200 L240,139 267,245 284,114 300,190 V380 H0Z"/>'
 )[$n]
 $card=View @"
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="306" Margin="10" Background="#181F2F" CornerRadius="16" BorderBrush="#2A3449" BorderThickness="1" Padding="7">
<StackPanel><Grid Height="350" Name="Poster" Cursor="Hand">
<Grid.Clip><RectangleGeometry Rect="0,0,290,350" RadiusX="11" RadiusY="11"/></Grid.Clip>
<Grid.Background><LinearGradientBrush StartPoint="0,0" EndPoint="0,0.65"><GradientStop Color="$top" Offset="0"/><GradientStop Color="$bottom" Offset="1"/></LinearGradientBrush></Grid.Background>
<Canvas><Ellipse Width="128" Height="128" Fill="$sun" Canvas.Left="81" Canvas.Top="55"/>$scene</Canvas>
<Border VerticalAlignment="Bottom" Height="160"><Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#000A1020" Offset="0"/><GradientStop Color="#FF090F20" Offset="1"/></LinearGradientBrush></Border.Background></Border>
<Viewbox VerticalAlignment="Bottom" Margin="22,0,22,32" MaxHeight="46"><TextBlock Name="Title" FontFamily="Segoe UI Black" Foreground="White"/></Viewbox>
<Image Name="Photo" Stretch="UniformToFill"/></Grid>
<TextBlock Name="Label" FontSize="17" FontWeight="SemiBold" Margin="9,10,9,2" TextTrimming="CharacterEllipsis"/>
<TextBlock Name="Status" Margin="9,0,9,10" Foreground="#65F2CC">APERÇU</TextBlock>
<DockPanel Name="Actions" Margin="7,0,7,8"><Button DockPanel.Dock="Right" Name="Remove" Content="Retirer"/><Button Name="Play" Margin="0,0,8,0" Background="#65F2CC" Foreground="#09251F" Content="▶   Jouer"/></DockPanel>
</StackPanel></Border>
"@
 $name=if($demo){$item}elseif($installed.ContainsKey($item)){$installed[$item].Name}else{[IO.Path]::GetFileNameWithoutExtension($item)}
 $card.FindName('Title').Text=$name.ToUpperInvariant()
 $card.FindName('Label').Text=$name
 $poster=$card.FindName('Poster')
 if($demo){$card.FindName('Actions').Visibility='Collapsed';$poster.Cursor='Arrow'}
 else{
 $poster.Tag=$item
 $poster.ToolTip='Choisir une jaquette JPG ou PNG'
 $status=$card.FindName('Status')
 $pic=Find-Image $item
 if($pic){try{
 $bitmap=New-Object Windows.Media.Imaging.BitmapImage
 $bitmap.BeginInit();$bitmap.CacheOption='OnLoad';$bitmap.DecodePixelWidth=600;$bitmap.UriSource=[uri]$pic;$bitmap.EndInit()
 $card.FindName('Photo').Source=$bitmap
 $status.Text=if($installed.ContainsKey($item)){$installed[$item].Platform}else{"Prêt à jouer"}
 }catch{$status.Text='Image illisible • Choisir une jaquette'}}
 else{
 if($item -like "xbox-*"){$attempted[$item]="Xbox • Choisir une image"}
 if(!$attempted.ContainsKey($item)){$queue.Enqueue($item);$attempted[$item]='Recherche sur Steam…'}
 $status.Text=$attempted[$item]
 }
 $poster.Add_MouseLeftButtonUp({param($s,$e)
 $dialog=New-Object Microsoft.Win32.OpenFileDialog
 $dialog.Filter='Jaquettes|*.jpg;*.jpeg;*.png'
 if($dialog.ShowDialog($win)){$manual[$s.Tag]=$dialog.FileName; Save-Library; Show-Games}
 })
 $play=$card.FindName('Play');$play.Tag=$item
 $play.Add_Click({param($s,$e)
 try{
 if($installed.ContainsKey($s.Tag)){
  $record=$installed[$s.Tag]
  if($record.Uri){Start-Process -FilePath $record.Uri;return}
  if($record.Exe){
   if(![IO.File]::Exists($record.Exe)){throw 'Jeu introuvable. Relance la détection.'}
   Start-Process -FilePath $record.Exe -WorkingDirectory ([IO.Path]::GetDirectoryName($record.Exe))
   return
  }
  if($s.Tag -match '^steam-(\d+)$'){Start-Process "steam://rungameid/$($Matches[1])";return}
  if($s.Tag -match '^xbox-([\w.\-]+![\w.\-]+)$'){Start-Process explorer.exe -ArgumentList "shell:AppsFolder\$($Matches[1])";return}
 }
 if(![IO.File]::Exists($s.Tag)){throw 'Jeu introuvable. Vérifie son emplacement.'}
 Start-Process -FilePath $s.Tag -WorkingDirectory ([IO.Path]::GetDirectoryName($s.Tag))
 }catch{[void][Windows.MessageBox]::Show($_.Exception.Message)}
 })
 $remove=$card.FindName('Remove');$remove.Tag=$item
 $remove.Add_Click({param($s,$e)
 $key=Game-Key $s.Tag
 if($installed.ContainsKey($key) -and $key -notin $script:hidden){$script:hidden+=$key}
 $script:games=@($script:games | Where-Object {$_ -ne $s.Tag});$manual.Remove($s.Tag);$attempted.Remove($s.Tag);Save-Library;Show-Games
 })
 }
 [void]$cards.Children.Add($card)
 }
}
function Update-Covers {
 if($script:worker){
 if(!$script:job.IsCompleted){return}
 try{[void]$script:worker.EndInvoke($script:job)}catch{}finally{$script:worker.Dispose();$script:worker=$null}
 $attempted[$script:current]='Jaquette indisponible • Choisir une image'
 Show-Games
 }
 while($queue.Count){
 $script:current=$queue.Dequeue()
 if($script:current -notin $script:games -or (Find-Image $script:current)){continue}
 $script:worker=[PowerShell]::Create()
 $query=if($installed.ContainsKey($script:current) -and $script:current -notlike "steam-*"){$installed[$script:current].Name}else{$null}
 [void]$script:worker.AddCommand((Join-Path $PSScriptRoot Cover.ps1)).AddArgument($script:current).AddArgument((Cache-Path $script:current)).AddArgument($query)
 $script:job=$script:worker.BeginInvoke()
 break
 }
}
function Add-Games($paths){
 foreach($path in $paths){
  $key=Game-Key $path
  $script:hidden=@($script:hidden | Where-Object {$_ -ne $key})
  if($key -eq $path -and $script:games -notcontains $path){$script:games+=$path}
 }
 Refresh-Games
 Save-Library;Show-Games
}
$win.FindName('AddGame').Add_Click({
 $dialog=New-Object Microsoft.Win32.OpenFileDialog
 $dialog.Filter='Jeux Windows|*.exe';$dialog.Multiselect=$true
 if($dialog.ShowDialog($win)){Add-Games $dialog.FileNames}
})
function Scan-Library {
 $script:installed=Get-InstalledGames
 Refresh-Games
 Show-Games
}
$win.FindName('Scan').Add_Click({Scan-Library})
$win.Title="Raptor Luncher · $($manifest.version)"
if($Health -or $Capture){
 Show-Games
 if($cards.Children.Count -ne 3){throw 'Preview'}
 $win.Width=1060;$win.Height=740
 $win.ShowInTaskbar=$false
 $win.Left=-10000;$win.WindowStartupLocation='Manual'
 $win.Content.Background=$win.Background
 $win.Show()
 $win.UpdateLayout()
 if($Capture){
  $view=$win.Content
  $scale=1920.0/$view.ActualWidth
  $bmp=[Windows.Media.Imaging.RenderTargetBitmap]::new(1920,[int]($view.ActualHeight*$scale),96*$scale,96*$scale,[Windows.Media.PixelFormats]::Pbgra32)
  $bmp.Render($view)
  $encoder=[Windows.Media.Imaging.PngBitmapEncoder]::new()
  $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
  $stream=[IO.File]::Create($Capture)
  try{$encoder.Save($stream)}finally{$stream.Dispose()}
 }
 $win.Close()
 if(!(Test-Path -LiteralPath "$PSScriptRoot\Cover.ps1")){throw 'Cover.ps1'}
 'OK'
}elseif($Check){
 Scan-Library
 foreach($card in $cards.Children){Write-Output "$($card.FindName('Label').Text) | $($card.FindName('Status').Text)"}
 $total=$installed.Count
 if(!$total -or $cards.Children.Count -ne $total){throw 'Scan'}
 Refresh-Games
 if($games.Count -ne $total){throw 'Duplicate'}
 $key=$games[0]
 $cards.Children[0].FindName('Remove').RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
 $hidden=@([IO.File]::ReadAllLines($hiddenFile))
 Refresh-Games
 if($key -in $games){throw 'Hidden'}
 Add-Games @($installed[$key].Folder+'\example.exe')
 if($games.Count -ne $total){throw 'Restore'}
 [IO.File]::Delete($hiddenFile);[IO.File]::Delete($file);[IO.File]::Delete($art);[IO.Directory]::Delete($cache);[IO.Directory]::Delete($root)
 "OK $total"
}elseif($Test){
 Show-Games
 if($cards.Children.Count -ne 3){throw 'Preview'}
 $sample=Join-Path $root 'Portal 2.exe'
 Add-Games @($sample,$sample)
 Update-Covers
 if(!$job.AsyncWaitHandle.WaitOne(30000)){throw 'Timeout'}
 Update-Covers
 if(!$cards.Children[0].FindName('Photo').Source){throw 'No cover'}
 $attempted.Clear();Show-Games
 if($queue.Count -or $cards.Children.Count -ne 1){throw 'Cache'}
 $manual[$sample]=Join-Path $root 'manual.jpg'
 [IO.File]::Copy((Cache-Path $sample),$manual[$sample])
 if((Find-Image $sample) -ne $manual[$sample]){throw 'Manual'}
 [IO.File]::Delete($manual[$sample])
 $cards.Children[0].FindName('Remove').RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
 if($games.Count -ne 0){throw 'Remove'}
 [IO.File]::Delete((Cache-Path $sample))
 [IO.File]::Delete($hiddenFile);[IO.File]::Delete($file);[IO.File]::Delete($art);[IO.Directory]::Delete($cache);[IO.Directory]::Delete($root)
 'OK preview, add, Steam, image, cache, manual, remove'
}else{
 Scan-Library
 $timer=[Windows.Threading.DispatcherTimer]::new()
 $timer.Interval=[timespan]::FromMilliseconds(350)
 $timer.Add_Tick({Update-Covers})
 $timer.Start()
 [void]$win.ShowDialog()
 $timer.Stop()
 if($worker){$worker.Dispose()}
}

