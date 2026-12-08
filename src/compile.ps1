# 一键编译：把 src 编成 bin\软件菜单.exe（需要 .NET Framework 4 的 csc，Windows 自带）
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $root
$src = $root
$out = Join-Path $repo 'bin\软件菜单.exe'
$csc = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe' }
if (-not (Test-Path $csc)) { Write-Host '找不到 csc'; exit 1 }
New-Item -ItemType Directory -Path (Join-Path $repo 'bin') -Force | Out-Null
$rsp = Join-Path $env:TEMP 'sm-csc.rsp'
$lines = @(
  '/target:winexe',
  '/nologo',
  "/win32icon:$src\icons\default.ico",
  "/out:$out",
  "/resource:$src\软件菜单.hta,menu.hta",
  "/resource:$src\watcher.js,watcher.js",
  "/resource:$src\icons\default.ico,icons\default.ico",
  '/reference:System.Windows.Forms.dll',
  '/reference:System.Drawing.dll',
  "$src\Shell2.cs"
)
Set-Content -Path $rsp -Value $lines -Encoding Default
& $csc ('@' + $rsp)
Write-Host ('csc exit=' + $LASTEXITCODE)