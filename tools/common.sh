# Shared settings for the tools. Override by exporting the variables before calling a tool.
PREFIX="${PREFIX:-$HOME/.var/app/com.usebottles.bottles/data/bottles/bottles/VCDS}"
RUNNER="${RUNNER:-$HOME/.var/app/com.usebottles.bottles/data/bottles/runners/wine-11.18-staging-amd64-wow64}"
LOGDIR="${LOGDIR:-$PWD}"

check_idle() {
  if pgrep -x wineserver >/dev/null || pgrep -x VCDS.EXE >/dev/null; then
    echo "A wineserver or VCDS is already running – close it first." >&2; exit 1
  fi
  [ -x "$RUNNER/bin/wine" ] || { echo "Runner not found: $RUNNER" >&2; exit 1; }
  [ -d "$PREFIX/drive_c/Ross-Tech/VCDS" ] || { echo "VCDS not found in prefix: $PREFIX" >&2; exit 1; }
}

# Run a command inside the Bottles Flatpak (same sandbox, libraries and hidraw access as Bottles itself).
in_bottles() { flatpak run --command=bash com.usebottles.bottles -c "$1"; }
