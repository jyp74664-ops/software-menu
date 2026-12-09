using System;
using System.IO;
using System.Reflection;
using System.Windows.Forms;
using System.Drawing;
using System.Diagnostics;
using System.Runtime.InteropServices;

static class Program
{
    const string VERSION = "20261209m";
    static readonly string APPDIR = Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData) + "\\SoftwareMenu\\";
    static NotifyIcon tray;
    static Process menuProc;
    static string HtaPath = APPDIR + "软件菜单.hta";
    static string PidFile = APPDIR + "menu.pid";
    static string VerFile = APPDIR + "version.txt";
    static string WatchPidFile = APPDIR + "_menuwatch.pid";

    [DllImport("user32.dll")] static extern IntPtr FindWindow(string cls, string title);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);

    static System.Threading.Mutex mutex;
    static bool created;

    [STAThread]
    static void Main()
    {
        mutex = new System.Threading.Mutex(true, "SoftwareMenuTraySingleInstance", out created);
        if (!created) { OpenMenu(); return; }
        Extract();
        Application.EnableVisualStyles();
        tray = new NotifyIcon();
        try { tray.Icon = LoadIcon(); } catch { }
        tray.Text = "软件菜单";
        var m = new ContextMenu();
        m.MenuItems.Add(new MenuItem("打开菜单", (s, e) => OpenMenu()));
        m.MenuItems.Add(new MenuItem("重新启动", (s, e) => RestartMenu()));
        m.MenuItems.Add(new MenuItem("退出", (s, e) => ExitAll()));
        tray.ContextMenu = m;
        tray.DoubleClick += (s, e) => OpenMenu();
        tray.Visible = true;
        OpenMenu();
        Application.Run();
    }

    static void Extract()
    {
        Directory.CreateDirectory(APPDIR);
        Directory.CreateDirectory(APPDIR + "icons");
        string old = "";
        try { if (File.Exists(VerFile)) old = File.ReadAllText(VerFile).Trim(); } catch { }
        if (old == VERSION) return;
        var asm = Assembly.GetExecutingAssembly();
        foreach (var name in asm.GetManifestResourceNames())
        {
            string target;
            if (name == "menu.hta") target = APPDIR + "软件菜单.hta";
            else if (name == "watcher.js") target = APPDIR + "watcher.js";
            else if (name.StartsWith("icons\\")) target = APPDIR + name;
            else continue;
            try
            {
                using (var st = asm.GetManifestResourceStream(name))
                using (var fs = File.Create(target))
                    st.CopyTo(fs);
            }
            catch { }
        }
        try { File.WriteAllText(VerFile, VERSION); } catch { }
    }

    static Icon LoadIcon()
    {
        var asm = Assembly.GetExecutingAssembly();
        var st = asm.GetManifestResourceStream("icons\\default.ico");
        return new Icon(st);
    }

    static void OpenMenu()
    {
        try
        {
            IntPtr h = FindWindow(null, "软件菜单");
            if (h != IntPtr.Zero) { ShowWindow(h, 9); SetForegroundWindow(h); return; }
        }
        catch { }
        try
        {
            menuProc = Process.Start(new ProcessStartInfo("mshta.exe", "\"" + HtaPath + "\""));
            if (menuProc != null) File.WriteAllText(PidFile, menuProc.Id.ToString());
        }
        catch { }
    }

    static void RestartMenu()
    {
        try
        {
            if (File.Exists(PidFile))
            {
                int pid = int.Parse(File.ReadAllText(PidFile).Trim());
                Process.GetProcessById(pid).Kill();
            }
        }
        catch { }
        try
        {
            if (File.Exists(WatchPidFile))
            {
                int pid = int.Parse(File.ReadAllText(WatchPidFile).Trim());
                Process.Start(new ProcessStartInfo("taskkill", "/F /PID " + pid) { CreateNoWindow = true, WindowStyle = ProcessWindowStyle.Hidden });
            }
        }
        catch { }
        System.Threading.Thread.Sleep(600);
        OpenMenu();
    }

    static void ExitAll()
    {
        try
        {
            if (File.Exists(PidFile))
            {
                int pid = int.Parse(File.ReadAllText(PidFile).Trim());
                Process.GetProcessById(pid).Kill();
            }
        }
        catch { }
        try
        {
            if (File.Exists(WatchPidFile))
            {
                int pid = int.Parse(File.ReadAllText(WatchPidFile).Trim());
                var p = Process.Start(new ProcessStartInfo("taskkill", "/F /PID " + pid) { CreateNoWindow = true, WindowStyle = ProcessWindowStyle.Hidden });
            }
        }
        catch { }
        try { tray.Visible = false; tray.Dispose(); } catch { }
        Application.Exit();
    }
}