# Tools

Diagnostic scripts used to find the Security Access problem. They are **not** needed for normal use of VCDS.
All of them start the Wine runner directly inside the Bottles Flatpak, because Bottles does not pass `WINEDEBUG` through.
Defaults (bottle `VCDS`, runner `wine-11.18-staging-amd64-wow64`, log in the current folder) are in `common.sh`
and can be overridden: `RUNNER=…/runners/soda-11.0-10 ./vcds-wine-debug.sh`.

| Script | Purpose |
|---|---|
| `vcds-wine-debug.sh [CHANNELS]` | VCDS with Wine debug channels (default `+timestamp,+hid` = every HID report in hex) |
| `vcds-wine-relay.sh` | VCDS with Wine relay limited to a whitelist of Windows API calls from VCDS.EXE |
| `vciconfig-test.sh [SECONDS]` | starts only VCIConfig and tells whether the SysLink hang occurs |
| `hid-log-to-text.sh LOG [FROM [TO]]` | one line per HID report from a `+hid` log, for comparing login packets |

Pitfalls learned on the way:
- `pgrep -f` with a pattern also matches the shell running it; use `pgrep -x wineserver` / `pgrep -x VCDS.EXE`.
- Wine passes paths starting with `/` to Linux (`\??\unix\…`) – a Windows program asking for `/dev/urandom` gets the real one.
- Files are opened by the **wineserver**, not by the program: an `LD_PRELOAD` shim must already be active when the wineserver starts.
