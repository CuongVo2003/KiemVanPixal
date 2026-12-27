Add-Type -AssemblyName System.Drawing
function Write-SpriteGrid($name, $cols, $size, $rects) {
  $src=[Drawing.Bitmap]::FromFile("$PWD\source\$name.png")
  $atlas=[Drawing.Bitmap]::new(($cols*$size),($cols*$size))
  $gfx=[Drawing.Graphics]::FromImage($atlas)
  $gfx.Clear([Drawing.Color]::Magenta)
  $i=0
  foreach($r in $rects){
    $crop=$src.Clone([Drawing.Rectangle]::new($r[0],$r[1],$r[2]-$r[0],$r[3]-$r[1]),$src.PixelFormat)
    $gfx.DrawImageUnscaled($crop, [int](($i%$cols)*$size+($size-$crop.Width)/2),[int]([Math]::Floor($i/$cols)*$size+($size-$crop.Height)/2))
    $crop.Dispose()
    $i++
  }
  $atlas.Save("$PWD\source\${name}Grid.png",[Drawing.Imaging.ImageFormat]::Png)
  $gfx.Dispose()
  $src.Dispose()
  $atlas.Dispose()
}
Write-SpriteGrid poses 3 480 @(@(0,0,414,412),@(414,0,835,412),@(835,0,1254,412),@(0,412,412,790),@(412,412,862,790),@(862,412,1254,790),@(0,790,375,1254),@(375,790,838,1254),@(838,790,1254,1254))
Write-SpriteGrid cast 2 660 @(@(0,0,627,627),@(627,0,1254,627),@(0,627,618,1254),@(618,627,1254,1254))
Write-SpriteGrid trees 2 674 @(@(0,0,623,570),@(623,0,1254,570),@(0,570,599,1220),@(599,570,1254,1220))

Write-SpriteGrid markets 2 716 @(@(0,0,690,672),@(690,0,1254,672),@(0,672,629,1254),@(629,672,1254,1254))