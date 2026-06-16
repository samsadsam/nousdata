#!/bin/sh
# kelam.sh — one-command installer for the Kelam CLI.
#
#   curl -fsSL https://raw.githubusercontent.com/samsadsam/nousdata/main/install.sh | sh
#
# Installs the `kelam` command (a thin, dependency-light client for the Kelam voice-agent
# platform) using the best available Python installer: uv > pipx > pip --user. It tries PyPI
# first and falls back to the prebuilt wheels attached to the GitHub release, so it works
# even before the packages are published to PyPI. Then it prints how to point the CLI at a
# server and authenticate.
#
# Environment overrides:
#   KELAM_PKG       package name to install           (default: kelam)
#   KELAM_VERSION   release tag for the wheel fallback (default: v0.1.0)
#   KELAM_API_URL   server the CLI talks to           (printed as a setup hint if set)
#   KELAM_INSTALLER force one of: uv | pipx | pip      (default: auto-detect)
set -eu

KELAM_PKG="${KELAM_PKG:-kelam}"
KELAM_VERSION="${KELAM_VERSION:-v0.1.0}"
REL="https://github.com/samsadsam/nousdata/releases/download/${KELAM_VERSION}"
CORE_WHL="kelam_core-0.1.0-py3-none-any.whl"
CLI_WHL="kelam-0.1.0-py3-none-any.whl"

RED=''; GRN=''; YEL=''; BLD=''; RST=''
if [ -t 1 ]; then RED='\033[31m'; GRN='\033[32m'; YEL='\033[33m'; BLD='\033[1m'; RST='\033[0m'; fi
say()  { printf "%b\n" "$*"; }
info() { say "${BLD}kelam${RST} $*"; }
warn() { say "${YEL}warning:${RST} $*" >&2; }
die()  { say "${RED}error:${RST} $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Download both wheels from the GitHub release into a temp dir and echo the dir path.
fetch_wheels() {
  d=$(mktemp -d)
  curl -fsSL -o "$d/$CORE_WHL" "$REL/$CORE_WHL" || die "could not download $CORE_WHL from the release"
  curl -fsSL -o "$d/$CLI_WHL"  "$REL/$CLI_WHL"  || die "could not download $CLI_WHL from the release"
  echo "$d"
}

info "installing the Kelam CLI ($KELAM_PKG)…"

installer="${KELAM_INSTALLER:-}"
if [ -z "$installer" ]; then
  if have uv;     then installer=uv
  elif have pipx; then installer=pipx
  elif have python3 || have python; then installer=pip
  else
    info "no uv/pipx/pip found — bootstrapping uv…"
    curl -fsSL https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
    have uv || die "uv bootstrap failed; install Python 3.11+ and re-run"
    installer=uv
  fi
fi

# Try PyPI first; if the package isn't there yet, install the prebuilt wheels from the release.
case "$installer" in
  uv)
    info "using uv tool install"
    if ! uv tool install --upgrade "$KELAM_PKG" 2>/dev/null; then
      info "not on PyPI yet — installing prebuilt wheels from the $KELAM_VERSION release"
      d=$(fetch_wheels)
      uv tool install --reinstall --find-links "$d" "$KELAM_PKG"
    fi ;;
  pipx)
    info "using pipx"
    if ! pipx install --force "$KELAM_PKG" 2>/dev/null; then
      info "not on PyPI yet — installing prebuilt wheels from the $KELAM_VERSION release"
      d=$(fetch_wheels)
      pipx install --force --pip-args "--find-links=$d" "$KELAM_PKG"
    fi ;;
  pip)
    PY=python3; have python3 || PY=python
    info "using $PY -m pip install --user"
    if ! "$PY" -m pip install --user --upgrade "$KELAM_PKG" 2>/dev/null; then
      info "not on PyPI yet — installing prebuilt wheels from the $KELAM_VERSION release"
      d=$(fetch_wheels)
      "$PY" -m pip install --user --upgrade --find-links "$d" "$KELAM_PKG"
    fi ;;
  *) die "unknown installer: $installer" ;;
esac

if ! have kelam; then
  warn "'kelam' isn't on your PATH yet."
  case "$installer" in
    uv)  warn "run: uv tool update-shell   (then restart your shell)" ;;
    pip) warn "add your user bin to PATH, e.g.  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
  esac
fi

say ""
info "${GRN}installed.${RST}"
say ""
say "Next steps:"
say "  1) Point the CLI at your server:"
if [ -n "${KELAM_API_URL:-}" ]; then
  say "       export KELAM_API_URL=${KELAM_API_URL}"
else
  say "       export KELAM_API_URL=https://<your-kelam-host>"
fi
say "  2) If the server requires a password (KELAM_API_PASSWORD set there):"
say "       export KELAM_PASSWORD=<the shared password>"
say "  3) Try it:"
say "       kelam list"
say ""
say "Tip: add the two exports to your ~/.zshrc or ~/.bashrc so they persist."
