// TJ20Plus — ALL PASSENGERS BUCKLE UP 20-player mod helper.
// Author: HunNingTuu (https://github.com/k694631546-sketch)
// Source: https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod
// For the All Passengers Buckle Up Demo build 1.0.0-27472029.
// It only adjusts two immediate values in the *running* game process. It does not
// modify files on disk, does not create persistent services, and does not open
// network connections. Source is provided under the MIT licence.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;

static class TJ20Helper
{
    const uint PROCESS_VM_OPERATION = 0x0008;
    const uint PROCESS_VM_READ = 0x0010;
    const uint PROCESS_VM_WRITE = 0x0020;
    const uint PROCESS_QUERY_INFORMATION = 0x0400;

    // RVA of the FOnlineSessionSettings construction mov in the host-creation routine.
    const long SESSION_SETTINGS_RVA = 0x4A3856F;
    // RVA of the GameSession->MaxPlayers immediate in ATJGameMode::InitGameState.
    const long GAME_SESSION_RVA = 0x4A47712;
    const int MIN_LIMIT = 6;
    const int MAX_LIMIT = 20;

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool ReadProcessMemory(IntPtr h, IntPtr addr, byte[] buf, IntPtr size, out IntPtr read);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool WriteProcessMemory(IntPtr h, IntPtr addr, byte[] buf, IntPtr size, out IntPtr written);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool VirtualProtectEx(IntPtr h, IntPtr addr, IntPtr size, uint newProtect, out uint oldProtect);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool CloseHandle(IntPtr h);

    static string LogPath
    {
        get
        {
            try { return Path.Combine(Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location), "TJ20Helper.log"); }
            catch { return null; }
        }
    }

    static void Log(string s)
    {
        try { if (LogPath != null) File.AppendAllText(LogPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff ") + s + "\r\n"); }
        catch { /* logging must never break applying the mod */ }
    }

    static void Out(string s) { try { Console.WriteLine(s); } catch { } }

    static byte[] Read(IntPtr hp, long addr, int len)
    {
        byte[] b = new byte[len]; IntPtr n = IntPtr.Zero;
        if (!ReadProcessMemory(hp, new IntPtr(addr), b, new IntPtr(len), out n) || n.ToInt64() != len)
            throw new InvalidOperationException("ReadProcessMemory failed at 0x" + addr.ToString("X") + " err=" + Marshal.GetLastWin32Error());
        return b;
    }

    static void Write(IntPtr hp, long addr, byte[] data)
    {
        uint oldProtect; IntPtr n = IntPtr.Zero;
        if (!VirtualProtectEx(hp, new IntPtr(addr), new IntPtr(data.Length), 0x40, out oldProtect))
            throw new InvalidOperationException("VirtualProtectEx failed at 0x" + addr.ToString("X") + " err=" + Marshal.GetLastWin32Error());
        bool ok;
        try { ok = WriteProcessMemory(hp, new IntPtr(addr), data, new IntPtr(data.Length), out n); }
        finally { uint ignored; VirtualProtectEx(hp, new IntPtr(addr), new IntPtr(data.Length), oldProtect, out ignored); }
        if (!ok || n.ToInt64() != data.Length)
            throw new InvalidOperationException("WriteProcessMemory failed at 0x" + addr.ToString("X") + " err=" + Marshal.GetLastWin32Error());
    }

    static Process FindGame()
    {
        Process[] candidates;
        try { candidates = Process.GetProcessesByName("TrashJet-Win64-Shipping"); }
        catch { return null; }
        Process best = null;
        string expected = null;
        try
        {
            // bin -> Scripts -> TJ20Plus -> Mods -> ue4ss -> Win64 (the game's binary directory)
            DirectoryInfo d = new DirectoryInfo(Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location));
            for (int i = 0; i < 5 && d != null; i++) d = d.Parent;
            if (d != null) expected = Path.Combine(d.FullName, "TrashJet-Win64-Shipping.exe");
        }
        catch { }
        foreach (Process p in candidates)
        {
            try
            {
                string path = p.MainModule.FileName;
                if (expected != null && string.Equals(Path.GetFullPath(path), Path.GetFullPath(expected), StringComparison.OrdinalIgnoreCase))
                    return p;
                if (best == null || p.StartTime > best.StartTime) best = p;
            }
            catch { if (best == null) best = p; }
        }
        return best;
    }

    static int Main(string[] args)
    {
        try
        {
            if (args.Length < 1) { Out("usage: TJ20Helper.exe apply <6-20> | status"); return 5; }
            string mode = args[0].ToLowerInvariant();
            int requested = -1;
            if (mode == "apply")
            {
                if (args.Length < 2 || !int.TryParse(args[1], out requested) || requested < MIN_LIMIT || requested > MAX_LIMIT)
                { Out("ERR invalid_limit"); return 5; }
            }
            else if (mode != "status") { Out("ERR unknown_command"); return 5; }

            Process game = FindGame();
            if (game == null) { Out("ERR game_not_running"); Log("game process not found"); return 2; }
            int pid = game.Id;
            long baseAddr = 0;
            try { baseAddr = game.MainModule.BaseAddress.ToInt64(); }
            catch (Exception ex) { Out("ERR cannot_read_game_module " + ex.Message); Log("module base failed " + ex.Message); return 2; }

            IntPtr hp = OpenProcess(PROCESS_VM_OPERATION | PROCESS_VM_READ | PROCESS_VM_WRITE | PROCESS_QUERY_INFORMATION, false, pid);
            if (hp == IntPtr.Zero) { Out("ERR open_process " + Marshal.GetLastWin32Error()); Log("OpenProcess failed err=" + Marshal.GetLastWin32Error()); return 2; }
            try
            {
                // These byte signatures identify the supported executable logic. If a
                // future game update changes them, stop before writing anything.
                byte[] s = Read(hp, baseAddr + SESSION_SETTINGS_RVA, 8);
                byte[] g = Read(hp, baseAddr + GAME_SESSION_RVA, 10);
                bool sigS = s[0] == 0x48 && s[1] == 0xC7 && s[2] == 0x45 && s[3] == 0x98 && s[4] >= 1 && s[4] <= 20 && s[5] == 0 && s[6] == 0 && s[7] == 0;
                bool sigG = g[0] == 0xC7 && g[1] == 0x80 && g[2] == 0xAC && g[3] == 0x02 && g[4] == 0 && g[5] == 0 && g[6] >= 1 && g[7] <= 20 && g[8] == 0 && g[9] == 0;
                if (!sigS || !sigG)
                {
                    Out("ERR unsupported_game_build signature_settings=" + sigS + " signature_gamesession=" + sigG + " pid=" + pid);
                    Log("signature mismatch pid=" + pid + " s=" + BitConverter.ToString(s) + " g=" + BitConverter.ToString(g));
                    return 3;
                }
                if (mode == "status")
                {
                    Out("OK pid=" + pid + " base=0x" + baseAddr.ToString("X") + " sessionLimit=" + s[4] + " gameSessionMaxPlayers=" + g[6]);
                    return 0;
                }

                byte[] val = BitConverter.GetBytes((uint)requested);
                Write(hp, baseAddr + SESSION_SETTINGS_RVA + 4, val);
                Write(hp, baseAddr + GAME_SESSION_RVA + 6, val);

                // Verify both immediates from the actual process memory.
                byte[] s2 = Read(hp, baseAddr + SESSION_SETTINGS_RVA, 8);
                byte[] g2 = Read(hp, baseAddr + GAME_SESSION_RVA, 10);
                if (s2[4] != requested || g2[6] != requested)
                {
                    Out("ERR verify_failed session=" + s2[4] + " gamesession=" + g2[6]);
                    Log("verify failed pid=" + pid + " requested=" + requested + " s2=" + BitConverter.ToString(s2) + " g2=" + BitConverter.ToString(g2));
                    return 4;
                }
                Out("OK pid=" + pid + " base=0x" + baseAddr.ToString("X") + " limit=" + requested);
                Log("applied pid=" + pid + " limit=" + requested + " session=" + BitConverter.ToString(s2) + " gamesession=" + BitConverter.ToString(g2));
                return 0;
            }
            finally { CloseHandle(hp); }
        }
        catch (Exception ex)
        {
            Out("ERR exception " + ex.Message);
            Log("EXCEPTION " + ex);
            return 99;
        }
    }
}
