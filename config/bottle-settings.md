# Bottle settings (Bottles Flatpak)

Only the settings that matter for VCDS. Everything else can stay at the Bottles defaults.

| Setting | Value | Why |
|---|---|---|
| Name | `VCDS` | used by the desktop entry and the tools |
| Environment | Application | plain Windows application, no gaming components needed |
| Architecture | win64 | VCDS ships 64-bit binaries |
| Runner | `wine-11.18-staging-amd64-wow64` (Kron4ek) | Wine 11.13–11.18: Security Access **and** Options → Config work |
| Program | `C:\Ross-Tech\VCDS\VCDS.EXE`, name `VCDS` | started by `bottles-cli run -b VCDS -p VCDS` |

In `~/.var/app/com.usebottles.bottles/data/bottles/bottles/VCDS/bottle.yml` the runner line reads:

```yaml
Runner: wine-11.18-staging-amd64-wow64
```

Change it only while the bottle is closed, then run `wineboot -u` once with the new runner, for example:

```sh
P=~/.var/app/com.usebottles.bottles/data/bottles/bottles/VCDS
R=~/.var/app/com.usebottles.bottles/data/bottles/runners/wine-11.18-staging-amd64-wow64
flatpak run --command=bash com.usebottles.bottles -c \
  "WINEPREFIX=$P WINEDLLOVERRIDES='mscoree,mshtml=' $R/bin/wine wineboot -u && $R/bin/wineserver -w"
```

`WINEDLLOVERRIDES='mscoree,mshtml='` suppresses the Mono/Gecko installer prompt; VCDS needs neither.

Notes:
- Each `flatpak run` of Bottles has its own wineserver: never start the same bottle from a second instance while VCDS runs.
- The Flatpak only sees folders you share with `flatpak override --user --filesystem=…`; save scans/logs there or inside the bottle
  (`drive_c/Ross-Tech/VCDS/Scans`, `…/Logs`, `…/Debug`).
