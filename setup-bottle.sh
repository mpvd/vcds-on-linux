#!/bin/bash
# Set up a Bottles bottle for Ross-Tech VCDS with a Wine runner that supports Security Access AND Options -> Config.
# See README.md. VCDS itself is NOT downloaded from anywhere but the source you enter (use the official Ross-Tech site).
#
# Usage: ./setup-bottle.sh [--name NAME] [--installer PATH_OR_URL] [--yes] [--skip-installer] [--no-desktop]
#   --name NAME              bottle name (default: VCDS)
#   --installer PATH_OR_URL  VCDS installer you downloaded yourself (local file) or its download URL; asked for if missing
#   --yes                    answer "yes" to the confirmation questions (sudo may still ask for a password)
#   --skip-installer         create bottle and runner only (for testing)
#   --no-desktop             do not create a menu entry
set -euo pipefail

RUNNER_NAME="wine-11.18-staging-amd64-wow64"
RUNNER_URL="https://github.com/Kron4ek/Wine-Builds/releases/download/11.18/${RUNNER_NAME}.tar.xz"
SUMS_URL="https://github.com/Kron4ek/Wine-Builds/releases/download/11.18/sha256sums.txt"
VCDS_PAGE="https://www.ross-tech.com/vcds/download/"
APP="com.usebottles.bottles"
DATA="$HOME/.var/app/$APP/data/bottles"
HERE="$(cd "$(dirname "$0")" && pwd)"

NAME="VCDS"; INSTALLER=""; YES=0; SKIP_INST=0; DESKTOP=1
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2 ;;
    --installer) INSTALLER="$2"; shift 2 ;;
    --yes) YES=1; shift ;;
    --skip-installer) SKIP_INST=1; shift ;;
    --no-desktop) DESKTOP=0; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done
PREFIX="$DATA/bottles/$NAME"

say()  { printf '\n== %s\n' "$*"; }
ask()  { [ "$YES" = 1 ] && return 0; read -r -p "$1 [y/N] " a; [[ "$a" =~ ^[YyJj] ]]; }
cli()  { flatpak run --command=bottles-cli "$APP" "$@"; }

say "Checks"
command -v flatpak >/dev/null || { echo "flatpak is not installed." >&2; exit 1; }
if ! flatpak info "$APP" >/dev/null 2>&1; then
  ask "Bottles (Flatpak) is not installed. Install it from Flathub now?" || exit 1
  flatpak install -y flathub "$APP"
fi
flatpak info --show-permissions "$APP" | grep -q 'devices=.*all' \
  || echo "WARNING: Bottles has no 'devices=all' permission – it cannot reach /dev/hidraw. Fix: flatpak override --user --device=all $APP"
# pgrep -x on process names only: "pgrep -f <app id>" would also match the shell that runs this script.
if pgrep -x bottles >/dev/null 2>&1 || pgrep -x wineserver >/dev/null 2>&1; then
  echo "Bottles (or a program in a bottle) is running – close it first; Bottles reads the runner list at start."; exit 1
fi
if ! grep -qs 'a0cb' /etc/udev/rules.d/*.rules; then
  echo "No udev rule for the HEX-V2 (0483:a0cb) found."
  if ask "Install $HERE/config/70-vcds-hexv2.rules to /etc/udev/rules.d/ (needs sudo)?"; then
    sudo install -m 644 "$HERE/config/70-vcds-hexv2.rules" /etc/udev/rules.d/70-vcds-hexv2.rules
    sudo udevadm control --reload && sudo udevadm trigger
  else
    echo "Skipped – VCDS will not find the interface without it (see config/70-vcds-hexv2.rules)."
  fi
fi
[ -e "$PREFIX" ] && { echo "A bottle named '$NAME' already exists ($PREFIX) – choose another --name." >&2; exit 1; }

say "Runner $RUNNER_NAME"
if [ -x "$DATA/runners/$RUNNER_NAME/bin/wine" ]; then
  echo "already installed"
else
  ask "Download $RUNNER_NAME (~96 MB) from Kron4ek/Wine-Builds on GitHub?" || exit 1
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  curl -fL --progress-bar -o "$TMP/$RUNNER_NAME.tar.xz" "$RUNNER_URL"
  curl -fsL -o "$TMP/sha256sums.txt" "$SUMS_URL"
  (cd "$TMP" && grep " $RUNNER_NAME.tar.xz\$" sha256sums.txt | sha256sum -c -)
  mkdir -p "$DATA/runners"
  tar -xJf "$TMP/$RUNNER_NAME.tar.xz" -C "$DATA/runners"
fi

say "Bottle '$NAME'"
cli new --bottle-name "$NAME" --environment application --arch win64 --runner "$RUNNER_NAME"
[ -d "$PREFIX/drive_c" ] || { echo "Bottle was not created ($PREFIX missing)." >&2; exit 1; }
grep -q "^Runner: $RUNNER_NAME\$" "$PREFIX/bottle.yml" || { echo "Bottle does not use $RUNNER_NAME – check bottle.yml." >&2; exit 1; }
echo "created: $PREFIX"

if [ "$SKIP_INST" = 1 ]; then say "Installer skipped (--skip-installer)"; exit 0; fi

say "VCDS installer"
cat <<EOF
VCDS is not included. Download the installer yourself from Ross-Tech (accept their license there),
e.g. from $VCDS_PAGE, and enter the downloaded file (or the direct download URL).
VCDS needs a genuine, licensed Ross-Tech interface.
EOF
if [ -z "$INSTALLER" ]; then
  read -r -p "Installer file or URL (suggestion: ~/Downloads/VCDS-Release-<version>-Installer.exe): " INSTALLER
fi
INSTALLER="${INSTALLER/#\~/$HOME}"
mkdir -p "$PREFIX/drive_c/vcds-setup"           # inside the bottle = visible to the Flatpak as C:\vcds-setup
case "$INSTALLER" in
  http://*|https://*) curl -fL --progress-bar -o "$PREFIX/drive_c/vcds-setup/VCDS-Installer.exe" "$INSTALLER" ;;
  *) [ -f "$INSTALLER" ] || { echo "File not found: $INSTALLER" >&2; exit 1; }
     cp "$INSTALLER" "$PREFIX/drive_c/vcds-setup/VCDS-Installer.exe" ;;
esac
cat <<'EOF'
The installer window opens now. In it:
  - install to C:\Ross-Tech\VCDS (default)
  - untick the legacy drivers and "Fix Windows HID power management" (not needed under Wine)
  - "Open Firewall" is only for the WLAN interface HEX-NET
  - at the end do not start VCDS, just close the installer
EOF
cli run -b "$NAME" -e "$PREFIX/drive_c/vcds-setup/VCDS-Installer.exe" >/dev/null 2>&1 || true
rm -rf "$PREFIX/drive_c/vcds-setup"
EXE="$PREFIX/drive_c/Ross-Tech/VCDS/VCDS.EXE"
[ -f "$EXE" ] || { echo "VCDS.EXE not found after the installer ($EXE)." >&2; exit 1; }

say "Program entry"
cli add -b "$NAME" -n VCDS -p "$EXE"

if [ "$DESKTOP" = 1 ]; then
  say "Menu entry"
  mkdir -p "$HOME/.local/share/applications"
  sed "s/run -b VCDS -p VCDS/run -b $NAME -p VCDS/; s/^Name=VCDS\$/Name=$NAME/" "$HERE/config/vcds.desktop" \
    > "$HOME/.local/share/applications/${NAME,,}.desktop"
  echo "~/.local/share/applications/${NAME,,}.desktop"
fi

say "Done"
cat <<EOF
Start VCDS from the menu or with:
  flatpak run --command=bottles-cli $APP run -b $NAME -p VCDS
Then: Options -> Port USB -> Test (expect "Interface: Found!"), Options -> Config (window must open),
and at the car a Security Access on a module (expect "accepted" without delay).
EOF
