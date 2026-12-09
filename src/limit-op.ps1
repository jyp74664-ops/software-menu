# limit-op.ps1 : elevated helper for SoftwareMenu network throttle column (ASCII-only on purpose)
# reads limit-cmd.txt (action<TAB>nonce<TAB>base<TAB>rateKB<TAB>path), applies QoS policy, updates limit.txt, writes limit-op-result.txt
$res = $env:APPDATA + '\SoftwareMenu'
$cmdF = $res + 'limit-cmd.txt'
$outF = $res + 'limit-op-result.txt'
$limF = $res + 'limit.txt'
$nonce = ''
try {
  $lines = @(Get-Content -Path $cmdF -Encoding Unicode)
  $parts = $lines[0] -split "`t"
  $action = $parts[0]
  $nonce = $parts[1]
  $base = $parts[2]
  $rateKB = [long]$parts[3]
  $path = $parts[4]
  if (-not $path) { $path = $base + '.exe' }
  $pname = 'MenuLimit_' + $base
  $bits = $rateKB * 8 * 1024
  $exist = Get-NetQosPolicy -Name $pname -ErrorAction SilentlyContinue
  if ($action -eq 'add') {
    if ($exist) { Set-NetQosPolicy -Name $pname -ThrottleRateActionBitsPerSecond $bits }
    else { New-NetQosPolicy -Name $pname -AppPathNameMatchCondition $path -ThrottleRateActionBitsPerSecond $bits }
  } else {
    if ($exist) { Remove-NetQosPolicy -Name $pname -Confirm:$false }
  }
  $keep = @()
  if (Test-Path $limF) {
    foreach ($l in (Get-Content -Path $limF -Encoding Unicode)) {
      if ($l -and ($l -split '\|\|\|')[0].ToLower() -ne $base) { $keep += $l }
    }
  }
  if ($action -eq 'add') { $keep += ($base + '|||' + $rateKB) }
  if ($keep.Count -gt 0) { $keep | Out-File -FilePath $limF -Encoding Unicode } else { if (Test-Path $limF) { Remove-Item $limF -Force } }
  ($nonce + '|ok|') | Out-File -FilePath $outF -Encoding Default
} catch {
  ($nonce + '|err|' + $_.Exception.Message) | Out-File -FilePath $outF -Encoding Default
}
Remove-Item -Path $cmdF -Force -ErrorAction SilentlyContinue