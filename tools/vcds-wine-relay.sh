#!/bin/bash
# Like vcds-wine-debug.sh, plus Wine "relay": every call from VCDS.EXE into a whitelist of Windows functions
# (file and HID I/O, registry, crypto, network, system information). Without a whitelist relay writes >1 GB in 30 s.
# Sets HKCU\Software\Wine\Debug (RelayFromInclude/RelayInclude) for the run and deletes it afterwards.
# Relay shows arguments as pointers only; for HID report contents use vcds-wine-debug.sh (+hid).
set -u
. "$(dirname "$0")/common.sh"
check_idle
INCL='advapi32;wintrust;iphlpapi;ws2_32;wininet;crypt32;bcrypt;setupapi;hid;secur32;version;kernelbase.RegOpenKeyExA;kernelbase.RegOpenKeyExW;kernelbase.RegQueryValueExA;kernelbase.RegQueryValueExW;kernelbase.RegCreateKeyExA;kernelbase.RegCreateKeyExW;kernelbase.RegSetValueExA;kernelbase.RegSetValueExW;kernel32.CreateFileA;kernel32.CreateFileW;kernel32.ReadFile;kernel32.WriteFile;kernel32.DeviceIoControl;kernel32.GetOverlappedResult;kernel32.WaitForSingleObject;kernel32.WaitForMultipleObjects;kernel32.CancelIo;kernel32.GetVolumeInformationA;kernel32.GetVolumeInformationW;kernel32.GetComputerNameA;kernel32.GetComputerNameW;kernel32.IsDebuggerPresent;kernel32.CheckRemoteDebuggerPresent;kernel32.GetSystemFirmwareTable;kernel32.CreateThread;kernel32.GetFileSize;kernel32.SetFilePointer;kernel32.GetSystemInfo;kernel32.GlobalMemoryStatusEx;user32.MessageBoxA;user32.MessageBoxW'
LOG="$LOGDIR/vcds-relay_$(date +%Y%m%d_%H%M%S).log"
echo "Log: $LOG"
in_bottles "cd '$PREFIX/drive_c/Ross-Tech/VCDS' && export WINEPREFIX='$PREFIX' WINEDLLOVERRIDES='mscoree,mshtml='
  '$RUNNER/bin/wine' reg add 'HKCU\\Software\\Wine\\Debug' /v RelayFromInclude /t REG_SZ /d 'vcds.exe' /f >/dev/null 2>&1
  '$RUNNER/bin/wine' reg add 'HKCU\\Software\\Wine\\Debug' /v RelayInclude /t REG_SZ /d '$INCL' /f >/dev/null 2>&1
  WINEDEBUG='+timestamp,+relay,+seh,+loaddll' '$RUNNER/bin/wine' VCDS.EXE
  '$RUNNER/bin/wine' reg delete 'HKCU\\Software\\Wine\\Debug' /f >/dev/null 2>&1
  '$RUNNER/bin/wineserver' -w" >"$LOG" 2>&1
echo "VCDS closed. Log: $LOG ($(du -h "$LOG" | cut -f1))"
