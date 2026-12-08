param([string]$drv = 'All')
$ErrorActionPreference = 'SilentlyContinue'
$res = (Split-Path -Parent $MyInvocation.MyCommand.Path) + '\'
Set-Content -Path ($res + 'scan-status.txt') -Value 'running' -Encoding Default

$excludeDirs = @('\Windows\', '\$RECYCLE.BIN\', '\System Volume Information\', '\Package Cache\', '\node_modules\', '\.pnpm-store\', '\Temp\', '\WinSxS\', '\assembly\', '\Microsoft.NET\', '\Start Menu\', '\AppData\Local\Packages', '\workspace\', '\models\', '\conversation-spill\', '\openCLawFiles\', '\workbuddy\')
$excludeNames = @('uninstall', 'update', 'repair', 'readme', 'crash', 'vcredist', 'vc_redist')

$lines = @()
$drives = @('C', 'D', 'E')
if ($drv -ne 'All') { $drives = @($drv) }
foreach ($drv in $drives) {
  $root = $drv + ':\'
  if (-not (Test-Path $root)) { continue }
  Get-ChildItem -Path $root -Recurse -Include '*.exe', '*.bat' -Force | ForEach-Object {
    $p = $_.FullName
    if ($_.Length -le 0) { return }
    if ($p.Substring(3).Split('\').Length -gt 3) { return }
    foreach ($x in $excludeDirs) { if ($p -like ('*' + $x + '*')) { return } }
    $ln = $_.Name.ToLower()
    foreach ($x in $excludeNames) { if ($ln -like ('*' + $x + '*')) { return } }
    $lines += $p
  }
}
$lines = $lines | Sort-Object -Unique
$lines | Set-Content -Path ($res + 'scan-results.txt') -Encoding Default
Set-Content -Path ($res + 'scan-status.txt') -Value ('done|' + $lines.Count) -Encoding Default