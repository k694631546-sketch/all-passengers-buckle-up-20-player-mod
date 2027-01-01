// TJ20Plus — ALL PASSENGERS BUCKLE UP 20-player mod helper.
// Author: HunNingTuu (https://github.com/k694631546-sketch)
// Source: https://github.com/k694631546-sketch/all-passengers-buckle-up-20-player-mod
// Supports the original Demo build 1.0.0-27472029 (CL 37023988) and the
// 2027-01-01 update (UE 5.8, CL 58210709). Unknown builds are still refused.
//
// Session limits: verifies two byte signatures, then adjusts two immediate
// constants in the running game process (never on disk).
// Airport restore: for the local save feature, verifies three further native
// signatures and invokes the game's own "return to lobby" / "begin boarding"
// routines from a short, self-contained thread stub. No DLL is injected and
// nothing is persisted by this helper. It opens no network connections.
// Source is provided under the MIT licence.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;

static class TJ20Helper
{
    const uint PROCESS_VM_OPERATION = 0x0008;
    const uint PROCESS_VM_READ = 0x0010;
    const uint PROCESS_VM_WRITE = 0x0020;
    const uint PROCESS_CREATE_THREAD = 0x0002;
    const uint PROCESS_QUERY_INFORMATION = 0x0400;
    const uint ACCESS = PROCESS_VM_OPERATION | PROCESS_VM_READ | PROCESS_VM_WRITE | PROCESS_CREATE_THREAD | PROCESS_QUERY_INFORMATION;

    const int MIN_LIMIT = 6;
    const int MAX_LIMIT = 20;

    // A build profile lists only addresses that were checked against that exact
    // Demo executable. Every profile is tried; nothing is scanned or guessed in
    // a live process. If neither complete profile matches, the helper stops.
    sealed class BuildProfile
    {
        public string Name;
        // FOnlineSessionSettings construction (NumPublicConnections imm32 at +4).
        public long SessionSettingsRva;
        // GameSession->MaxPlayers immediate in InitGameState (imm32 at +6).
        public long GameSessionRva;
        // void(GameMode*, bool nextDay); void(GameMode*); void(GameMode*).
        public long ReturnToLobbyRva;
        public long RefreshAtAirportRva;
        public long BeginBoardingRva;
        public byte[] ReturnToLobbySig;
        public byte[] RefreshAtAirportSig;
        public byte[] BeginBoardingSig;
    }

    static readonly BuildProfile[] PROFILES = new BuildProfile[]
    {
        // Original build, live-verified in v4.1.0 (kept for users who have not updated).
        new BuildProfile
        {
            Name = "demo-27472029",
            SessionSettingsRva = 0x4A3856F,
            GameSessionRva = 0x4A47712,
            ReturnToLobbyRva = 0x4A52D70,
            RefreshAtAirportRva = 0x4A4D6D0,
            BeginBoardingRva = 0x4A548E0,
            ReturnToLobbySig = Hex("48 89 5C 24 10 48 89 74 24 18 48 89 7C 24 20 55 41 54 41 55 41 56 41 57 48 8B EC 48 83 EC 50 44 0F B6 E2 48 8B F9 E8 B5 2D B9 FD 33 F6 48 39 B7"),
            RefreshAtAirportSig = Hex("48 8B C4 48 89 70 18 48 89 78 20 55 48 8D 68 E8 48 81 EC 10 01 00 00 0F 29 70 E8 48 8B 05 8E 89 F6 04 48 33 C4 48 89 45 F0 48 8B F1 33 FF E8 4D"),
            BeginBoardingSig = Hex("40 55 53 56 48 8D 6C 24 B9 48 81 EC 00 01 00 00 48 8B 05 89 17 F6 04 48 33 C4 48 89 45 07 48 83 B9 08 03 00 00 00 48 8B F1 0F 84 DF 05 00 00 33")
        },
        // 2026-12-31 game update (FileVersion ++UE5+Release-5.8-CL-58210709,
        // exe SHA-256 36f6ccd0096d16670a583c209e329642fbbac1774858d26d51eeb43b1fad5c0e).
        // All three 48-byte native signatures are unique in that executable;
        // both capacity patterns still have their original encoding/offsets.
        new BuildProfile
        {
            Name = "ue58-58210709",
            SessionSettingsRva = 0x4A2349F,
            GameSessionRva = 0x4A34FF2,
            ReturnToLobbyRva = 0x4A409A0,
            RefreshAtAirportRva = 0x4A3B1A0,
            BeginBoardingRva = 0x4A42530,
            ReturnToLobbySig = Hex("48 89 5C 24 10 48 89 74 24 18 48 89 7C 24 20 55 41 54 41 55 41 56 41 57 48 8B EC 48 83 EC 50 44 0F B6 E2 48 8B F9 E8 65 6A BA FD 33 F6 48 39 B7"),
            RefreshAtAirportSig = Hex("48 8B C4 48 89 70 18 48 89 78 20 55 48 8D 68 E8 48 81 EC 10 01 00 00 0F 29 70 E8 48 8B 05 BE 5E F9 04 48 33 C4 48 89 45 F0 48 8B F1 33 FF E8 5D"),
            BeginBoardingSig = Hex("40 55 53 56 48 8D 6C 24 B9 48 81 EC 00 01 00 00 48 8B 05 39 EB F8 04 48 33 C4 48 89 45 07 48 83 B9 08 03 00 00 00 48 8B F1 0F 84 E0 05 00 00 33")
        }
    };

    const uint THREAD_MAGIC_LEAVE = 0x544A3231; // "TJ21"
    const uint THREAD_MAGIC_START = 0x544A3232; // "TJ22"
    const uint NATIVE_TIMEOUT_MS = 20000;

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
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr VirtualAllocEx(IntPtr h, IntPtr addr, UIntPtr size, uint allocType, uint protect);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool VirtualFreeEx(IntPtr h, IntPtr addr, UIntPtr size, uint freeType);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr CreateRemoteThread(IntPtr h, IntPtr attrs, UIntPtr stack, IntPtr start, IntPtr param, uint flags, out uint tid);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern uint WaitForSingleObject(IntPtr h, uint ms);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool GetExitCodeThread(IntPtr h, out uint code);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool FlushInstructionCache(IntPtr h, IntPtr start, UIntPtr size);

    class GameStateInfo
    {
        public byte Phase;
        public bool Staging;
        public int Money;
        public int Quota;
        public int QuotaEarned;
        public int Day;
    }

    static byte[] Hex(string s)
    {
        s = s.Replace(" ", "").Trim();
        byte[] b = new byte[s.Length / 2];
        for (int i = 0; i < b.Length; i++) b[i] = byte.Parse(s.Substring(i * 2, 2), NumberStyles.HexNumber, CultureInfo.InvariantCulture);
        return b;
    }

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

    static bool SamePrefix(byte[] actual, byte[] expected)
    {
        if (actual == null || actual.Length < expected.Length) return false;
        for (int i = 0; i < expected.Length; i++) if (actual[i] != expected[i]) return false;
        return true;
    }

    static bool CheckNativeSignatures(IntPtr hp, long baseAddr, BuildProfile profile)
    {
        bool ret = SamePrefix(Read(hp, baseAddr + profile.ReturnToLobbyRva, profile.ReturnToLobbySig.Length), profile.ReturnToLobbySig);
        bool refresh = SamePrefix(Read(hp, baseAddr + profile.RefreshAtAirportRva, profile.RefreshAtAirportSig.Length), profile.RefreshAtAirportSig);
        bool begin = SamePrefix(Read(hp, baseAddr + profile.BeginBoardingRva, profile.BeginBoardingSig.Length), profile.BeginBoardingSig);
        return ret && refresh && begin;
    }

    static long ParseAddressArg(string raw)
    {
        if (string.IsNullOrEmpty(raw)) throw new ArgumentException("empty address");
        string s = raw.Trim();
        if (s.StartsWith("0x", StringComparison.OrdinalIgnoreCase)) s = s.Substring(2);
        if (s.Length == 0 || s.Length > 15) throw new ArgumentException("bad address");
        long v;
        if (!long.TryParse(s, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out v) || v <= 0)
            throw new ArgumentException("bad address");
        return v;
    }

    static GameStateInfo ReadState(IntPtr hp, long gmAddr, long gsAddr)
    {
        byte[] ptr = Read(hp, gmAddr + 0x308, 8);
        long actualGs = BitConverter.ToInt64(ptr, 0);
        if (actualGs != gsAddr)
            throw new InvalidOperationException("GameState pointer mismatch gm+0x308=0x" + actualGs.ToString("X") + " expected=0x" + gsAddr.ToString("X"));
        byte[] b = Read(hp, gsAddr + 0x300, 0x30);
        byte[] day = Read(hp, gsAddr + 0x330, 4);
        GameStateInfo s = new GameStateInfo();
        s.Staging = b[4] != 0;
        s.Phase = b[0x11];
        s.Money = BitConverter.ToInt32(b, 0x18);
        s.Quota = BitConverter.ToInt32(b, 0x20);
        s.QuotaEarned = BitConverter.ToInt32(b, 0x24);
        s.Day = BitConverter.ToInt32(day, 0);
        return s;
    }

    static string Describe(GameStateInfo s)
    {
        return "phase=" + s.Phase + " staging=" + s.Staging + " day=" + s.Day + " money=" + s.Money + " quota=" + s.Quota + " earned=" + s.QuotaEarned;
    }

    static void AppendBytes(List<byte> b, params byte[] more) { b.AddRange(more); }

    static void AppendMovRegImm64(List<byte> b, byte rex, byte opcode, long imm)
    {
        b.Add(rex); b.Add(opcode); b.AddRange(BitConverter.GetBytes(imm));
    }

    static byte[] BuildLeaveStub(long baseAddr, long gmAddr, BuildProfile profile)
    {
        List<byte> c = new List<byte>();
        // push rbx; sub rsp,0x20 -> two native calls with 32-byte shadow space.
        AppendBytes(c, 0x53, 0x48, 0x83, 0xEC, 0x20);
        AppendBytes(c, 0x48, 0xBB); c.AddRange(BitConverter.GetBytes(gmAddr)); // mov rbx, gm
        // mov rcx,rbx; xor edx,edx; mov rax, ReturnToLobby; call rax
        AppendBytes(c, 0x48, 0x8B, 0xCB, 0x33, 0xD2);
        AppendMovRegImm64(c, 0x48, 0xB8, baseAddr + profile.ReturnToLobbyRva);
        AppendBytes(c, 0xFF, 0xD0);
        // mov rcx,rbx; mov rax, RefreshAtAirport; call rax
        AppendBytes(c, 0x48, 0x8B, 0xCB);
        AppendMovRegImm64(c, 0x48, 0xB8, baseAddr + profile.RefreshAtAirportRva);
        AppendBytes(c, 0xFF, 0xD0);
        // mov eax, magic; add rsp,0x20; pop rbx; ret
        c.Add(0xB8); c.AddRange(BitConverter.GetBytes(THREAD_MAGIC_LEAVE));
        AppendBytes(c, 0x48, 0x83, 0xC4, 0x20, 0x5B, 0xC3);
        return c.ToArray();
    }

    static byte[] BuildStartDayStub(long baseAddr, long gmAddr, BuildProfile profile)
    {
        List<byte> c = new List<byte>();
        // sub rsp,0x28; mov rcx, gm; mov rax, BeginBoarding; call rax; mov eax, magic; add rsp,0x28; ret
        AppendBytes(c, 0x48, 0x83, 0xEC, 0x28);
        AppendMovRegImm64(c, 0x48, 0xB9, gmAddr);
        AppendMovRegImm64(c, 0x48, 0xB8, baseAddr + profile.BeginBoardingRva);
        AppendBytes(c, 0xFF, 0xD0);
        c.Add(0xB8); c.AddRange(BitConverter.GetBytes(THREAD_MAGIC_START));
        AppendBytes(c, 0x48, 0x83, 0xC4, 0x28, 0xC3);
        return c.ToArray();
    }

    static uint RunStub(IntPtr hp, byte[] stub, uint expectedMagic, string tag)
    {
        IntPtr remote = IntPtr.Zero, thread = IntPtr.Zero;
        bool created = false, completed = false;
        try
        {
            remote = VirtualAllocEx(hp, IntPtr.Zero, new UIntPtr((uint)stub.Length), 0x3000, 0x40);
            if (remote == IntPtr.Zero) throw new InvalidOperationException("VirtualAllocEx failed err=" + Marshal.GetLastWin32Error());
            IntPtr written;
            if (!WriteProcessMemory(hp, remote, stub, new IntPtr(stub.Length), out written) || written.ToInt32() != stub.Length)
                throw new InvalidOperationException("WriteProcessMemory(stub) failed err=" + Marshal.GetLastWin32Error());
            FlushInstructionCache(hp, remote, new UIntPtr((uint)stub.Length));
            uint tid;
            thread = CreateRemoteThread(hp, IntPtr.Zero, UIntPtr.Zero, remote, IntPtr.Zero, 0, out tid);
            if (thread == IntPtr.Zero) throw new InvalidOperationException("CreateRemoteThread failed err=" + Marshal.GetLastWin32Error());
            created = true;
            uint wait = WaitForSingleObject(thread, NATIVE_TIMEOUT_MS);
            if (wait == 0)
            {
                uint code;
                if (!GetExitCodeThread(thread, out code)) throw new InvalidOperationException("GetExitCodeThread failed err=" + Marshal.GetLastWin32Error());
                completed = true;
                Log("native " + tag + " thread finished tid=" + tid + " exit=0x" + code.ToString("X") + " stubLen=" + stub.Length);
                if (code != expectedMagic) throw new InvalidOperationException("unexpected thread exit code 0x" + code.ToString("X"));
                return code;
            }
            if (wait == 0x102) throw new TimeoutException("native " + tag + " timed out after " + NATIVE_TIMEOUT_MS + " ms");
            throw new InvalidOperationException("WaitForSingleObject returned " + wait + " err=" + Marshal.GetLastWin32Error());
        }
        finally
        {
            if (thread != IntPtr.Zero) CloseHandle(thread);
            if (remote != IntPtr.Zero && (!created || completed)) VirtualFreeEx(hp, remote, UIntPtr.Zero, 0x8000);
        }
    }

    static int RunNative(IntPtr hp, long baseAddr, int pid, string mode, long gmAddr, long gsAddr, BuildProfile profile)
    {
        if (mode == "leaveflight")
        {
            GameStateInfo before = ReadState(hp, gmAddr, gsAddr);
            Log("native leaveflight requested pid=" + pid + " gm=0x" + gmAddr.ToString("X") + " gs=0x" + gsAddr.ToString("X") + " " + Describe(before));
            byte[] stub = BuildLeaveStub(baseAddr, gmAddr, profile);
            RunStub(hp, stub, THREAD_MAGIC_LEAVE, "leaveflight");
            GameStateInfo after = ReadState(hp, gmAddr, gsAddr);
            if (after.Phase != 0)
            {
                Out("ERR leaveflight_phase phase=" + after.Phase);
                Log("native leaveflight phase verification failed pid=" + pid + " " + Describe(after));
                return 7;
            }
            Log("native leaveflight ok pid=" + pid + " " + Describe(after));
            Out("OK leaveflight pid=" + pid + " phase=0 staging=" + after.Staging + " day=" + after.Day + " money=" + after.Money);
            return 0;
        }

        GameStateInfo pre = ReadState(hp, gmAddr, gsAddr);
        if (pre.Phase != 0 || pre.Staging)
        {
            Out("ERR startday_precondition phase=" + pre.Phase + " staging=" + pre.Staging);
            Log("native startday refused pid=" + pid + " " + Describe(pre));
            return 7;
        }
        Log("native startday requested pid=" + pid + " gm=0x" + gmAddr.ToString("X") + " gs=0x" + gsAddr.ToString("X") + " " + Describe(pre));
        byte[] startStub = BuildStartDayStub(baseAddr, gmAddr, profile);
        RunStub(hp, startStub, THREAD_MAGIC_START, "startday");
        GameStateInfo done = ReadState(hp, gmAddr, gsAddr);
        if (done.Phase != 1)
        {
            Out("ERR startday_phase phase=" + done.Phase);
            Log("native startday phase verification failed pid=" + pid + " " + Describe(done));
            return 7;
        }
        Log("native startday ok pid=" + pid + " " + Describe(done));
        Out("OK startday pid=" + pid + " phase=1 staging=" + done.Staging + " day=" + done.Day + " money=" + done.Money);
        return 0;
    }

    static int Main(string[] args)
    {
        try
        {
            if (args.Length < 1)
            {
                Out("usage: TJ20Helper.exe apply <6-20> | status | leaveflight <gmAddr> <gsAddr> | startday <gmAddr> <gsAddr>");
                return 5;
            }
            string mode = args[0].ToLowerInvariant();
            int requested = -1;
            long gmAddr = 0, gsAddr = 0;
            bool nativeMode = mode == "leaveflight" || mode == "startday";
            if (mode == "apply")
            {
                if (args.Length < 2 || !int.TryParse(args[1], out requested) || requested < MIN_LIMIT || requested > MAX_LIMIT)
                { Out("ERR invalid_limit"); return 5; }
            }
            else if (mode == "status") { }
            else if (nativeMode)
            {
                if (args.Length < 3) { Out("ERR usage_addresses"); return 5; }
                try { gmAddr = ParseAddressArg(args[1]); gsAddr = ParseAddressArg(args[2]); }
                catch (Exception ex) { Out("ERR invalid_address " + ex.Message); return 5; }
            }
            else { Out("ERR unknown_command"); return 5; }

            Process game = FindGame();
            if (game == null) { Out("ERR game_not_running"); Log("game process not found"); return 2; }
            int pid = game.Id;
            long baseAddr = 0;
            try { baseAddr = game.MainModule.BaseAddress.ToInt64(); }
            catch (Exception ex) { Out("ERR cannot_read_game_module " + ex.Message); Log("module base failed " + ex.Message); return 2; }

            IntPtr hp = OpenProcess(ACCESS, false, pid);
            if (hp == IntPtr.Zero) { Out("ERR open_process " + Marshal.GetLastWin32Error()); Log("OpenProcess failed err=" + Marshal.GetLastWin32Error()); return 2; }
            try
            {
                // Try complete, known build profiles. Both capacity signatures must
                // match the same profile before any byte is written. A future game
                // update that changes them still stops safely here.
                BuildProfile profile = null;
                byte[] s = null, g = null;
                bool sigS = false, sigG = false;
                foreach (BuildProfile candidate in PROFILES)
                {
                    byte[] cs = Read(hp, baseAddr + candidate.SessionSettingsRva, 8);
                    byte[] cg = Read(hp, baseAddr + candidate.GameSessionRva, 10);
                    bool csOk = cs[0] == 0x48 && cs[1] == 0xC7 && cs[2] == 0x45 && cs[3] == 0x98 && cs[4] >= 1 && cs[4] <= 20 && cs[5] == 0 && cs[6] == 0 && cs[7] == 0;
                    bool cgOk = cg[0] == 0xC7 && cg[1] == 0x80 && cg[2] == 0xAC && cg[3] == 0x02 && cg[4] == 0 && cg[5] == 0 && cg[6] >= 1 && cg[7] <= 20 && cg[8] == 0 && cg[9] == 0;
                    if (s == null) { s = cs; g = cg; sigS = csOk; sigG = cgOk; }
                    if (csOk && cgOk) { profile = candidate; s = cs; g = cg; sigS = csOk; sigG = cgOk; break; }
                }
                if (profile == null)
                {
                    Out("ERR unsupported_game_build signature_settings=" + sigS + " signature_gamesession=" + sigG + " pid=" + pid);
                    Log("signature mismatch pid=" + pid + " profiles=" + PROFILES.Length + " s=" + BitConverter.ToString(s) + " g=" + BitConverter.ToString(g));
                    return 3;
                }
                bool nativeSigs = CheckNativeSignatures(hp, baseAddr, profile);
                if (mode == "status")
                {
                    Out("OK pid=" + pid + " base=0x" + baseAddr.ToString("X") + " profile=" + profile.Name + " sessionLimit=" + s[4] + " gameSessionMaxPlayers=" + g[6] + " nativeSignatures=" + nativeSigs);
                    return 0;
                }
                if (nativeMode)
                {
                    if (!nativeSigs)
                    {
                        Out("ERR unsupported_native_signatures pid=" + pid);
                        Log("native signature mismatch pid=" + pid + " profile=" + profile.Name);
                        return 3;
                    }
                    return RunNative(hp, baseAddr, pid, mode, gmAddr, gsAddr, profile);
                }

                byte[] val = BitConverter.GetBytes((uint)requested);
                Write(hp, baseAddr + profile.SessionSettingsRva + 4, val);
                Write(hp, baseAddr + profile.GameSessionRva + 6, val);

                // Verify both immediates from the actual process memory.
                byte[] s2 = Read(hp, baseAddr + profile.SessionSettingsRva, 8);
                byte[] g2 = Read(hp, baseAddr + profile.GameSessionRva, 10);
                if (s2[4] != requested || g2[6] != requested)
                {
                    Out("ERR verify_failed session=" + s2[4] + " gamesession=" + g2[6]);
                    Log("verify failed pid=" + pid + " profile=" + profile.Name + " requested=" + requested + " s2=" + BitConverter.ToString(s2) + " g2=" + BitConverter.ToString(g2));
                    return 4;
                }
                Out("OK pid=" + pid + " base=0x" + baseAddr.ToString("X") + " limit=" + requested);
                Log("applied pid=" + pid + " profile=" + profile.Name + " limit=" + requested + " session=" + BitConverter.ToString(s2) + " gamesession=" + BitConverter.ToString(g2));
                return 0;
            }
            finally { CloseHandle(hp); }
        }
        catch (Exception ex)
        {
            Out("ERR exception " + ex.GetType().Name + " " + ex.Message);
            Log("EXCEPTION " + ex);
            return 99;
        }
    }
}
