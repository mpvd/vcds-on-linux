# VCDS on Linux (Wine / Bottles) – including Security Access

*Deutsche Fassung: [README.de.md](README.de.md)*

> ## ✅ 100 % of VCDS functions on Linux with Wine 11.18
>
> Ross-Tech VCDS 26.9.0.4 with a genuine **HEX-V2** runs **completely** under Wine **11.18**
> ([Kron4ek build](https://github.com/Kron4ek/Wine-Builds/releases/tag/11.18) `wine-11.18-staging-amd64-wow64`) in Bottles:
> auto-scan, fault codes, measuring values, coding, **Security Access (login codes) and adaptation with login**, and **Options → Config**.
> Tested on Kubuntu 26.04 with a Škoda Superb III (2022).

Many other Wine versions break one of two things: Security Access fails with

```
Controller refused the key 31347!
Error FFFFFF91: Torque Converter locked
```

after a pause of about 5 seconds (Wine ≤ 11.12, including Bottles' default runner), or Options → Config hangs without a window
(Wine ≥ 11.21). This repository explains both Wine bugs, shows which versions work, documents the setup, and lists the technical
details we found along the way.

> Not affiliated with Ross-Tech. VCDS is **not** included – you need a genuine, licensed interface and VCDS from
> [ross-tech.com](https://www.ross-tech.com/). Ross-Tech does not support Wine. Everything here is at your own risk;
> wrong coding or adaptation can disable control modules.

## Which Wine version does what

| Wine version | Security Access (login codes, function 16) | Options → Config (VCIConfig) | Reason | How we know |
|---|---|---|---|---|
| up to 11.12 – e.g. `soda-11.0`, Bottles' default | ❌ **fails** with "Error FFFFFF91" | ✅ works | HID write bug in Wine (cause 1) | tested with 11.0 |
| **11.13 – 11.18** | ✅ **works** | ✅ **works** | neither bug present | **tested with 11.18 – recommended** |
| 11.19 – 11.20 | should work | should work | neither bug present in the source code | not usable here: the Kron4ek 11.20 builds crash at start-up (in `wine-preloader`) on the test system; 11.19 not tried |
| from 11.21 – e.g. 11.22-staging | ✅ works | ❌ **hangs** – no window, 100 % CPU | SysLink regression in Wine (cause 2, [bug 60937](https://bugs.winehq.org/show_bug.cgi?id=60937)) | tested with 11.22 |

Everything else (scans, fault codes, measuring values, coding, adaptation without login) worked with every version we could start.

## Setup

### Quick: setup script

[`setup-bottle.sh`](setup-bottle.sh) does everything except the clicks in the VCDS installer:

```sh
git clone https://github.com/mpvd/vcds-on-linux && cd vcds-on-linux
./setup-bottle.sh                       # asks for the VCDS installer
./setup-bottle.sh --installer ~/Downloads/VCDS-Release-26.9.0-Installer-EN.exe   # or pass it directly
```

It checks Flatpak/Bottles and the Flatpak device permission, offers to install the udev rule (sudo), downloads the Kron4ek runner and
verifies its SHA-256, creates the bottle (`bottles-cli new … --runner wine-11.18-staging-amd64-wow64`), copies your VCDS installer into the
bottle and starts it, registers `VCDS.EXE` as a Bottles program and creates a menu entry. Options: `--name`, `--yes`, `--skip-installer`,
`--no-desktop` (see `--help`).

**VCDS is not included and not downloaded by the script from anywhere but the file or URL you enter.** Download the installer yourself
from [ross-tech.com/vcds/download](https://www.ross-tech.com/vcds/download/) and accept Ross-Tech's license there.

### Manual setup (tested)

1. **USB access (udev):** copy [`config/70-vcds-hexv2.rules`](config/70-vcds-hexv2.rules) to `/etc/udev/rules.d/` and run
   `sudo udevadm control --reload && sudo udevadm trigger`. The file number must be **below 73**, otherwise `uaccess` does not apply.
2. **Bottles:** install `com.usebottles.bottles` from Flathub. It needs the device permission (`devices=all`, default on Flathub;
   check with `flatpak info --show-permissions com.usebottles.bottles`) to reach `/dev/hidraw*`.
3. **Runner:** download `wine-11.18-staging-amd64-wow64.tar.xz` from
   [Kron4ek/Wine-Builds release 11.18](https://github.com/Kron4ek/Wine-Builds/releases/tag/11.18), check it against `sha256sums.txt`,
   and extract it to `~/.var/app/com.usebottles.bottles/data/bottles/runners/`. **Restart Bottles** so it sees the new runner.
4. **Bottle:** create a bottle named `VCDS`, environment *Application*, runner `wine-11.18-staging-amd64-wow64`
   (GUI, or `flatpak run --command=bottles-cli com.usebottles.bottles new --bottle-name VCDS --environment application --arch win64 --runner wine-11.18-staging-amd64-wow64`).
5. **VCDS installer:** the Bottles Flatpak cannot see arbitrary folders such as `~/Downloads`. Copy the installer into the bottle, e.g.
   `…/bottles/VCDS/drive_c/vcds-setup/`, and start it there (*Run Executable* in Bottles, or `bottles-cli run -b VCDS -e <path>`).
   Install to `C:\Ross-Tech\VCDS`. Untick the legacy drivers and *"Fix Windows HID power management"* (not needed under Wine);
   *"Open Firewall"* is only for the WLAN interface HEX-NET.
6. **Program entry:** add `C:\Ross-Tech\VCDS\VCDS.EXE` as program `VCDS` (Bottles → *Add Shortcuts*, or
   `bottles-cli add -b VCDS -n VCDS -p ~/.var/app/com.usebottles.bottles/data/bottles/bottles/VCDS/drive_c/Ross-Tech/VCDS/VCDS.EXE`).
   The menu entry [`config/vcds.desktop`](config/vcds.desktop) starts exactly this program (`bottles-cli run -b VCDS -p VCDS`).
7. **First start:** VCDS → Options → Port **USB** → **Test** must show *Interface: Found!*. Without a car, *Status: Questionable* and
   0.00 V are normal. Options → **Config** must open its window.
8. **Optional:** a folder the bottle can save scans to: `flatpak override --user --filesystem=<folder> com.usebottles.bottles`.

**Not needed:** no Wine registry changes, no DLL overrides, no Mono/Gecko, no Windows drivers – Wine's `winebus.sys` uses the HEX-V2 via
hidraw out of the box.

**Interface registration:** a new HEX-V2 is registered/activated once in Options → Config. Here this was done under Wine 11.0; under 11.18
Config opens and shows *Unit Registered*, but a fresh registration was not repeated. The car's VIN is registered by VCDS itself on the
first connection.

**Tested with:** Kubuntu 26.04 (KDE Plasma, Wayland, kernel 7.0), Bottles 67.7 (Flatpak), Kron4ek `wine-11.18-staging-amd64-wow64`,
VCDS 26.9.0.4 (EN installer), HEX-V2 firmware 2.63, Škoda Superb III (3V, 2022).

**Changing the runner later:** close VCDS, change the runner, run `wineboot -u` once with the new runner (set
`WINEDLLOVERRIDES='mscoree,mshtml='`, otherwise Wine asks to install Mono, which VCDS does not need), then test Port, Config **and**
a login before relying on it. Switching 11.0 → 11.22 → 11.18 on the same prefix worked here.

## At the car

- Ignition on (start button without brake), engine off, selector in P, parking brake on.
- **Unlatch the bonnet/hood:** VCDS once reported that the hood must be open (it mentioned SFD, although no module showed SFD in the
  auto-scan). Letting it pop up with the interior release is enough – it does not need to be fully opened. The driver's door was open as well.
- On this car (Škoda Superb III), module 09 only allows writing its adaptation channels after Security Access
  (31347 is the publicly known code for 09).

## Options → Config and firmware updates

Config (VCIConfig.exe) manages the **interface**, not the car: registration/activation, **firmware update**, VIN upgrade, WLAN settings
(HEX-NET only). Day-to-day work does not need it, but a VCDS update often asks for new interface firmware, which is installed via Config.
Wine 11.13–11.18 handles both. **Firmware updates on Wine ≤ 11.12:** we have not tested this. A user in the
[Ross-Tech forum](https://forums.ross-tech.com/index.php?threads/52417/) reports a successful HEX-V2 firmware update under Wine 11.0, and
Ross-Tech considers it safe to try in most cases – but since cause 1 affects long HID transfers, a Wine version from 11.13 on is the safer
choice.

## Ross-Tech is working on it

Ross-Tech staff confirmed the Security Access problem under Wine in the forum thread
[Debian Linux Success](https://forums.ross-tech.com/index.php?threads/52417/) (November 2026) and announced a fix in VCDS's HID send routines
for the next beta (2026-12-01), which is also meant to cover the SFD token transmission. Once that beta is out, older Wine versions should
work for Security Access too. Ross-Tech does not officially support Wine, but is happy to hear what works.
The root cause described here was posted in the same thread
([reply of 2026-12-05](https://forums.ross-tech.com/index.php?threads/52417/post-465949)).

## Cause 1: HID write byte count (Wine ≤ 11.12) – breaks Security Access

VCDS talks to the HEX-V2 with 64-byte HID reports. Almost every message fits into one report. The Security Access request is the only
**multi-part** message from PC to interface: 134 bytes, split into three reports carrying 60 + 60 + 14 bytes. VCDS advances through the
buffer by *bytes written minus 4 header bytes*.

Up to Wine 11.12, `hidclass.sys` reports **one byte less** than written for devices that use report IDs (`WriteFile` returns 63 instead
of 64). VCDS therefore advances by **59** instead of 60: part 3 carries 16 instead of 14 bytes and everything from byte 60 on is shifted
by one. The interface rejects the packet within 1 ms, VCDS waits ~5 s for a proper answer and then reports FFFFFF91 – the login never
reaches the car.

| | Part lengths (byte 1 of each report) | Total | Interface answer |
|---|---|---|---|
| Windows | `3c` / `3c` / `0e` = 60 + 60 + 14 | 134 ✅ | encrypted reply after ~82 ms |
| Wine ≤ 11.12 | `3c` / `3c` / `10` = 60 + 60 + 16 | 136 ❌ | rejection after 1 ms |
| Wine 11.18 / 11.22 | `3c` / `3c` / `0e` | 134 ✅ | encrypted reply after ~82 ms |

Fixed upstream in **Wine 11.13** by commit
[`135ae82`](https://github.com/wine-mirror/wine/commit/135ae829199108e7168662c740fc076b0d841bce)
*"hidclass: Return the full report length from IOCTL_HID_WRITE_REPORT."* (2026-06-30). USB traces: [`evidence/`](evidence/).

## Cause 2: SysLink regression (Wine ≥ 11.21) – breaks Options → Config

VCIConfig contains a SysLink control with the text `<A HREF="http://www.ross-tech.com/privacy.php">privacy policy.</A>`. Since Wine
11.21 the line-break loop in `SYSLINK_Render` no longer advances for this text, so VCIConfig spins at 100 % CPU before its window
appears. With `WINEDEBUG=+syslink` the last trace line is `SYSLINK_ParseText` of that string; with Wine 11.18 the same control
continues normally.

Most likely cause: commit [`1e3979f`](https://github.com/wine-mirror/wine/commit/1e3979fd3ce8696ca3f8887d97a46386f044895c)
*"comctl32_v6: Don't skip BreakChar in SYSLINK_Render."* (2026-10-26, first in Wine 11.21). Between 11.18 and 11.22 the only other
change to `syslink.c` just initializes a variable; a bisect was not possible because the 11.20 builds did not start here.
`syslink.c` is unchanged in 11.23 and 12.0-rc1, so those are presumably affected too.
**Reported upstream as [Wine bug 60937](https://bugs.winehq.org/show_bug.cgi?id=60937).**
Confirmed by the Wine developer in bug 60937: the existing tests did not cover the case where the control has only a width and
height of 1; then the loop in `SYSLINK_Render` does not consume any character and loops forever. A patch is in preparation
([merge request 12907](https://gitlab.winehq.org/wine/wine/-/merge_requests/12907)).

## Troubleshooting

- **"Error FFFFFF91: Torque Converter locked" after a pause** → Wine ≤ 11.12; switch the runner (see table).
- **Config shows no window** → Wine ≥ 11.21; end `VCIConfig.exe` (VCDS keeps running) and switch to 11.13–11.18.
- **Connection drops** → check that the adapter's `power/control` under `/sys/bus/usb/devices` is `on` (optional line in the udev rule).
- **Debug output under Bottles:** Bottles only passes the variables listed in `Inherited_Environment_Variables`, so `WINEDEBUG` does not
  arrive. Start the runner directly – see [`tools/`](tools/).

## Technical details (for further analysis)

What we observed while tracing VCDS 26.9.0.4 with the HEX-V2 under Wine (`+hid`, `+relay`) and on Windows (USBPcap, Process Monitor):

**USB / HID**
- HEX-V2: USB `0483:a0cb`, one HID collection (usage page `0xFF00`, usage `0x0001`), input and output reports 64 bytes including the
  report ID, no feature reports. On Windows it uses the standard `HidUsb` driver (`hexnet.inf` only sets `EnhancedPowerManagementEnabled=0`).
- Only interrupt transfers (OUT endpoint `0x01`, IN endpoint `0x81`); no control transfers, SET_REPORT/GET_REPORT or feature reports
  during a session.

**Message framing** (the payload of type `04` is encrypted by VCDS)
- Byte 0 report ID (`01` PC → interface, `02` interface → PC), byte 1 payload length in this report (max `0x3c` = 60),
  byte 2 / 3 part number / number of parts, payload from byte 4.
- Payload type `04` = encrypted channel: byte 5 total payload length, bytes 6–7 a repeated byte – `f0`…`ff` for normal messages,
  `80 80` for the Security Access request, `ff ff` for the interface's own three-part message during connection set-up (also length `0x86`).
- Payload types `53` / `4d` = unencrypted query / answer, e.g. `53 04 15 42` → `4d 09 15 00 69 12 01 01 …`.
  The rejection of a malformed packet is `4d 06 ff 00 01 b5`.
- Keep-alive: a short `04 16 …` exchange about every 0.75–0.8 s.

**Security Access sequence**
1. On the click, VCDS reads `d1.bin` … `d4.bin` from its program folder (written when a control module is opened, and also by
   Options → Test) and writes the first half of the line in `Debug\SECLog.CSV`.
2. Two short messages, then 32 random bytes, then the 134-byte request (`04 86 80 80 …`) in three reports about 1 ms apart.
3. Windows: encrypted answer after ~82 ms, "Security access … accepted!". Wine ≤ 11.12: rejection after 1 ms; VCDS waits 5 s
   (`WaitForSingleObject(…, 5000)`), cancels the read (`CancelIo`), reopens the HID device about 4 s later and only then shows
   FFFFFF91. The error text is misleading (`0x91` is the UDS code for "torque converter clutch locked", but no control module answered).
4. Under Wine, `Debug\DEBUG-VIN.DLM` (encrypted, intended for Ross-Tech support) was written at the time of the failed attempts;
   on Windows it did not appear. Adaptations are logged in `Debug\AdpLog.CSV`.

**Random numbers**
- Before **every** random number VCDS first tries to open `/dev/urandom`, then `/dev/random`, and only then uses the Windows CryptoAPI
  (`CryptAcquireContext` with "Microsoft Base Cryptographic Provider v1.0") – 155 times in a short session on Windows, where both paths
  fail (`C:\dev\…` not found).
- Wine hands paths starting with `/` to Linux, so under Wine VCDS actually uses the Linux devices: 2 bytes per normal message, 32 bytes
  before the Security Access request. This is **not** the cause of the login problem – hiding both devices from Wine changed nothing.

**Other observations**
- `VCDS.EXE` is packed (imports are resolved at run time); at start the Authenticode signatures of `VCDS.EXE` and `RTUS64.DLL` are
  checked (`WinVerifyTrust`, passes under Wine). No network access happens during Security Access.
- During Security Access the only registry access on Windows is the CryptoAPI (`…\Cryptography\Defaults\Provider\…`, `MachineGuid`).
- The VCDS build was byte-identical on Windows and Linux; firmware and registration of the interface were the same.

## How it was found

1. Wine traces showed the timeline above: the interface rejects one three-part packet, the login never reaches the car.
2. A USB capture of the same login on Windows showed part lengths 60/60/14 instead of 60/60/16. The one-byte offset led to the
   `hidclass` write count, already fixed upstream in Wine 11.13 – a Wine 11.22 runner fixed Security Access.
3. With 11.22, Config hung; tracing `+syslink` and comparing the Wine sources of each release led to the SysLink regression in 11.21,
   and Wine 11.18 turned out to be the version where everything works.

## Repository contents

| Path | Content |
|---|---|
| [`setup-bottle.sh`](setup-bottle.sh) | sets up runner, bottle, VCDS installation, program and menu entry |
| [`config/`](config/) | udev rule, desktop entry, notes on the bottle settings |
| [`tools/`](tools/) | scripts to run VCDS / VCIConfig with Wine debug channels and to turn `+hid` logs into readable report lists |
| [`evidence/`](evidence/) | USB traces of the Security Access request: Wine 11.0 (fails), Windows (works), Wine 11.18 and 11.22 (work) |

## License

[MIT](LICENSE). VCDS, HEX-V2 and Ross-Tech are trademarks of Ross-Tech, LLC.
