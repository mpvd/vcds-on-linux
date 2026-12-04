# Evidence: the Security Access packet on the USB bus

Same laptop, same genuine HEX-V2 (firmware 2.63), same car, same VCDS 26.9.0.4 (byte-identical on Windows and Linux).
Each file shows the HID reports around one login attempt on module 09. The payload (`04 …`) is encrypted by VCDS and cannot be read;
only the framing matters here.

Report layout: byte 0 = report ID (`01` PC→adapter, `02` adapter→PC), byte 1 = payload length in this report,
byte 2/3 = part / number of parts, then the payload. The login request is the only three-part message from the PC.

| File | Part 3 header | Sum of parts | Result |
|---|---|---|---|
| `wine-11.0_login_rejected.txt` | `01 10 03 03` (16 bytes) | 60 + 60 + 16 = 136 | rejected after 1 ms (`02 06 01 01 4d 06 ff 00 01 b5`) → FFFFFF91 |
| `windows_login_accepted.txt` | `01 0e 03 03` (14 bytes) | 60 + 60 + 14 = 134 | encrypted answer after ~82 ms → accepted |
| `wine-11.22_login_accepted.txt` | `01 0e 03 03` | 134 | accepted |
| `wine-11.18_login_accepted.txt` | `01 0e 03 03` | 134 | accepted |

On Wine 11.0 the second part also starts with the last byte of the first part (`… ee dc` | `dc 57 …`): VCDS advanced by 59 instead of
60 bytes because `WriteFile` reported 63 instead of 64 bytes written (fixed in Wine 11.13, commit 135ae829199108e7168662c740fc076b0d841bce).
