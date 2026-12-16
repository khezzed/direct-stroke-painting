<#
.SYNOPSIS
  Captures 2x Retina full-frame, focal close-up crops, mid-painting live-tool
  snapshots, and opposing animation frames (f=0 vs f=8) for visual self-critique
  of a direct-stroke HTML5 Canvas painting.

.EXAMPLE
  .\capture-2x-inspect.ps1 -HtmlPath "C:\path\to\painting.html" -OutDir "C:\path\to\scratch" -Prefix "v1"
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$HtmlPath,

  [Parameter(Mandatory = $true)]
  [string]$OutDir,

  [string]$Prefix = "inspect",

  [string]$BrowserPath = ""
)

$ErrorActionPreference = "Stop"

if (-not $BrowserPath) {
  $candidates = @(
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
  )
  $BrowserPath = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $BrowserPath -or -not (Test-Path $BrowserPath)) {
  throw "No Chromium/Edge executable found. Pass -BrowserPath explicitly."
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$resolved = (Resolve-Path $HtmlPath).Path
$fileUrl = "file:///" + ($resolved -replace "\\", "/")

function Invoke-Capture([string]$Query, [string]$OutFile, [int]$Scale = 2) {
  $prof = Join-Path $OutDir ("prof_" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
  try {
    $url = "$fileUrl$Query"
    Start-Process -FilePath $BrowserPath -ArgumentList @(
      "--headless=new",
      "--no-sandbox",
      "--disable-gpu-sandbox",
      "--user-data-dir=$prof",
      "--window-size=900,560",
      "--force-device-scale-factor=$Scale",
      "--virtual-time-budget=4500",
      "--screenshot=$OutFile",
      $url
    ) -Wait
  } finally {
    if (Test-Path $prof) { Remove-Item -Recurse -Force $prof -ErrorAction SilentlyContinue }
  }
}

$finalPng = Join-Path $OutDir "${Prefix}_final_2x.png"
$f0Png    = Join-Path $OutDir "${Prefix}_anim_f0.png"
$f8Png    = Join-Path $OutDir "${Prefix}_anim_f8.png"
$mid1Png  = Join-Path $OutDir "${Prefix}_tool_early.png"
$mid2Png  = Join-Path $OutDir "${Prefix}_tool_late.png"

Write-Output "Capturing 2x final painting..."
Invoke-Capture "?pct=1" $finalPng 2

Write-Output "Capturing animation frames f=0 and f=8..."
Invoke-Capture "?anim=1&f=0" $f0Png 1
Invoke-Capture "?anim=1&f=8" $f8Png 1

Write-Output "Capturing live adaptive tool snapshots..."
Invoke-Capture "?pct=0.18" $mid1Png 1
Invoke-Capture "?pct=0.92" $mid2Png 1

# Auto-crop 2x focal quadrants from the 1800x1120 screenshot for razor-sharp visual inspection
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Bitmap]::FromFile($finalPng)
$crops = @(
  @{ name = "${Prefix}_crop_sky_birds.png";   r = @(460, 40,  760, 290) },
  @{ name = "${Prefix}_crop_left_peak.png";   r = @(210, 80,  560, 320) },
  @{ name = "${Prefix}_crop_right_peak.png";  r = @(900, 70,  680, 340) },
  @{ name = "${Prefix}_crop_reflections.png"; r = @(380, 390, 940, 300) },
  @{ name = "${Prefix}_crop_fg_left.png";     r = @(210, 500, 560, 290) },
  @{ name = "${Prefix}_crop_fg_right.png";    r = @(940, 330, 640, 450) }
)

foreach ($c in $crops) {
  $x = [Math]::Max(0, [Math]::Min($c.r[0], $img.Width - 10))
  $y = [Math]::Max(0, [Math]::Min($c.r[1], $img.Height - 10))
  $w = [Math]::Min($c.r[2], $img.Width - $x)
  $h = [Math]::Min($c.r[3], $img.Height - $y)
  $rect = New-Object System.Drawing.Rectangle($x, $y, $w, $h)
  $bmp = $img.Clone($rect, $img.PixelFormat)
  $bmp.Save((Join-Path $OutDir $c.name), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
$img.Dispose()

Get-ChildItem (Join-Path $OutDir "${Prefix}_*.png") | Select-Object Name, Length
