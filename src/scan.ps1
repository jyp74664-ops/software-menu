param([string]$drv = 'All')
$ErrorActionPreference = 'SilentlyContinue'
$res = (Split-Path -Parent $MyInvocation.MyCommand.Path) + '\'
$t0 = [DateTimeOffset]::Now.ToUnixTimeSeconds()
Set-Content -Path ($res + 'scan-status.txt') -Value ('running|0|' + $t0) -Encoding Default

$excludeDirs = @('\Windows\', '\$RECYCLE.BIN\', '\System Volume Information\', '\Package Cache\', '\node_modules\', '\.pnpm-store\', '\Temp\', '\WinSxS\', '\assembly\', '\Microsoft.NET\', '\Start Menu\', '\AppData\Local\Packages', '\workspace\', '\models\', '\conversation-spill\', '\openCLawFiles\', '\workbuddy\')
$excludeNames = @('uninstall', 'update', 'repair', 'readme', 'crash', 'vcredist', 'vc_redist')

$lines = @()
$hits = 0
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
    $hits++
    if ($hits % 50 -eq 0) { Set-Content -Path ($res + 'scan-status.txt') -Value ('running|' + $hits + '|' + $t0) -Encoding Default }
  }
}
$lines = $lines | Sort-Object -Unique
$lines | Set-Content -Path ($res + 'scan-results.txt') -Encoding Default
$el = [DateTimeOffset]::Now.ToUnixTimeSeconds() - $t0
Set-Content -Path ($res + 'scan-status.txt') -Value ('done|' + $lines.Count + '|' + $el) -Encoding Default