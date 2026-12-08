// watcher.js - hidden background state writer for software menu
// launched by the menu hta on open (wscript //B, no window), killed on menu close.
// every 6s: hidden powershell (Run window=0) dumps "name|||cmdline" per process into _menuwatch.csv (UTF-16)
// own pid into _menuwatch.pid. no Exec anywhere = no console flash.
var sh = new ActiveXObject('WScript.Shell');
var fso = new ActiveXObject('Scripting.FileSystemObject');
var SELF = WScript.ScriptFullName;
var DIR = SELF.substring(0, SELF.lastIndexOf('\\') + 1);
var OUT = DIR + '_menuwatch.csv';
var PIDF = DIR + '_menuwatch.pid';

var mypid = 0;
try {
  var w = GetObject('winmgmts:');
  var e = new Enumerator(w.ExecQuery("SELECT ProcessId FROM Win32_Process WHERE CommandLine LIKE '%watcher.js%'"));
  for (; !e.atEnd(); e.moveNext()) {
    var p = e.item().ProcessId;
    if (p > mypid) mypid = p;
  }
} catch (ex) {}
try {
  var fp = fso.CreateTextFile(PIDF, true);
  fp.Write('' + mypid);
  fp.Close();
} catch (ex2) {}

while (true) {
  try {
    sh.Run('powershell -NoProfile -Command "Get-CimInstance Win32_Process | ForEach-Object { $_.Name + \'|||\' + $_.CommandLine + \'|||\' + $_.WorkingSetSize + \'|||\' + $_.ExecutablePath + \'|||\' + $_.CreationDate.ToString(\'yyyy-MM-dd HH:mm:ss\') } | Set-Content -Encoding Unicode \'' + OUT + '\'"', 0, false);
  } catch (e2) {}
  WScript.Sleep(6000);
}
