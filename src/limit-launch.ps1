# limit-launch.ps1 : non-elevated launcher invoked by the HTA; pops one UAC prompt and runs limit-op.ps1 elevated
$op = Join-Path $PSScriptRoot 'limit-op.ps1'
Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $op + '"')