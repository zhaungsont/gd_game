# Draw original bilingual sign faces for the UE01 geometry pass.
param([string]$Project = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$art = Join-Path $Project 'SourceAssets\UE01\art'
[void][IO.Directory]::CreateDirectory($art)
$names=@(
 '永和豆漿|早餐 • 飯糰     原味蛋餅   35    冰豆漿   20|903421|ffe898',
 '建成五金行|水電材料    工具批發    02-2782-3829|17405b|fff6dd',
 '福安大藥局|健康諮詢      PHARMACY     健保特約|106750|e4ffe6',
 '南洋理髮廳|NAN YANG     男仕剪髮   150|efe0bb|2a3842',
 '阿泉牛肉麵|紅燒牛肉麵    滷味    酸辣湯|ad3424|fff3cc',
 '金明眼鏡|JIN MING     OPTICAL     驗光配鏡|18354c|f8e5be',
 '四季便利店|24 H      FOUR SEASONS   •   DAILY MART|167460|f9f2d8',
 '世昌機車行|專業維修  •  快速保養  •  機車托運|ac3828|ffffe9',
 '大安洗衣店|精緻乾洗    自助洗衣    LAUNDRY|1c5866|dae9f2',
 '萬華彩券行|台灣彩券      大樂透  •  威力彩|ffc846|762c26',
 '美美水果行|產地直送     台灣水果     FRESH FRUIT|35523c|f0e9ad',
 '大眾房屋|租屋  •  買賣  •  代書   02-2706-7739|912832|f6d596',
 '和平東路三段|Heping E. Rd.   Sec. 3    ↑|135844|fffef4',
 '大安路二段|Daan Rd.   Sec. 2     →|145f51|f7fff3',
 '科技大樓站|TECHNOLOGY BUILDING     BR08     出口 1|16435a|f3f6e9',
 '禁止進入|隔離管制區     QUARANTINE    •    KEEP OUT|9c251b|fff4ce',
 '前方施工|道路封閉     ROAD CLOSED      請改道|eb973a|211f19',
 '緊急公告|請往最近避難所疏散    EMERGENCY NOTICE|eee8d6|6b241c'
)
function Get-SignBrush([string]$hex){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#'+$hex))}
$rng=[Random]::new(7845)
for($n=0;$n -lt $names.Count;$n++){
 $word,$sub,$bg,$fg=$names[$n].Split('|')
 foreach($vertical in @($false,$true)){
  if ($vertical -and $n -ge 12){continue}
  $w=if($vertical){256}else{1024}
  $h=if($vertical){1024}else{256}
  $bmp=[Drawing.Bitmap]::new($w,$h)
  $g=[Drawing.Graphics]::FromImage($bmp)
  $g.TextRenderingHint='AntiAliasGridFit'
  $f=Get-SignBrush $fg
  $b=Get-SignBrush $bg
  $g.Clear($b.Color)
  $g.DrawRectangle([Drawing.Pen]::new($f.Color,5),8,8,$w-17,$h-17)
  $fmt=[Drawing.StringFormat]::new()
  $fmt.Alignment='Center';$fmt.LineAlignment='Center'
  $font=[Drawing.Font]::new('Microsoft JhengHei',134,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
  if($vertical){
    $dy=956/$word.Length
    for($i=0;$i -lt $word.Length;$i++){
     $g.DrawString([string]$word[$i],$font,$f,128,([single](25+$dy*($i+.5))),$fmt)
    }
    $key="v$n"
  }else{
    $g.FillRectangle($f,14,183,996,59)
    $g.DrawString(($word.ToCharArray() -join ' '),$font,$f,512,89,$fmt)
    $f2=[Drawing.Font]::new('Microsoft JhengHei',35,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
    $g.DrawString($sub,$f2,$b,512,210,$fmt);$f2.Dispose()
    $key="h$n"
  }
  $wear=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(38,32,21,17))
  for($i=0;$i -lt 95;$i++){$g.FillRectangle($wear,$rng.Next($w),0,$rng.Next(1,6),$rng.Next(1,58))}
  for($i=0;$i -lt 2900;$i++){$g.FillRectangle($wear,$rng.Next($w),$rng.Next($h),$rng.Next(1,5),$rng.Next(1,5))}
  $g.Dispose();$bmp.Save("$art/$key.png",[Drawing.Imaging.ImageFormat]::Png)
  foreach($obj in $font,$f,$b,$fmt,$bmp,$wear){$obj.Dispose()}
 }
}
