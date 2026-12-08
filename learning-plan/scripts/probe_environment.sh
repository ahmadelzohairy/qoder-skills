#!/usr/bin/env bash
# Read-only capability report for planning a study setup. Linux and macOS are
# fully covered; other platforms report partial/unknown instead of guessing.
# No installs, no elevation.
# Usage: probe_environment.sh [out.txt]
set -u

out="${1:-}"
[ -n "$out" ] && exec >"$out"

emit() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
first() { for c in "$@"; do have "$c" && { printf '%s' "$c"; return 0; }; done; return 1; }

if have timeout; then TO="timeout 2"; elif have gtimeout; then TO="gtimeout 2"; else TO=""; fi

ver() { # label candidates...
  label=$1; shift
  c=$(first "$@") || { emit "$label: missing"; return; }
  v=$($TO "$c" --version 2>&1 | head -1) || v=""
  emit "$label: ${v:-present}"
}

pres() { # label candidates...
  label=$1; shift
  first "$@" >/dev/null && emit "$label: present" || emit "$label: missing"
}

kernel=$(uname -s 2>/dev/null || echo unknown)
arch=$(uname -m 2>/dev/null || echo unknown)
emit "# environment probe — $(date -u +%Y-%m-%dT%H:%MZ)"
emit "platform: $kernel $arch"

ram=""
case "$kernel" in
  Linux)
    [ -r /etc/os-release ] && { . /etc/os-release; emit "os: ${PRETTY_NAME:-unknown}"; }
    [ -r /proc/meminfo ] && ram=$(awk '/MemTotal/{print int($2/1048576)}' /proc/meminfo 2>/dev/null)
    ;;
  Darwin)
    os=$(sw_vers -productVersion 2>/dev/null) || os=""
    [ -n "$os" ] && emit "os: macOS $os"
    ram=$(sysctl -n hw.memsize 2>/dev/null | awk '{print int($1/1073741824)}')
    ;;
  MINGW*|MSYS*|CYGWIN*)
    emit "os: Windows shell ($kernel) — probe coverage is partial"
    ;;
  *)
    emit "os: unknown ($kernel)"
    ;;
esac
emit "ram_gb: ${ram:-unknown}"
cores=$(getconf _NPROCESSORS_ONLN 2>/dev/null || nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null)
emit "cores: ${cores:-unknown}"
home_free=$(df -h "${HOME:-.}" 2>/dev/null | awk 'NR==2{print $4}') || home_free=""
emit "disk_home_free: ${home_free:-unknown}"

case "$kernel" in
  Linux|Darwin)
    if sudo -n true 2>/dev/null; then
      emit "admin: passwordless elevation available"
    elif have sudo; then
      emit "admin: elevation needs a password prompt (assume none)"
    else
      emit "admin: no elevation tool (user-space installs only)"
    fi
    ;;
esac

gpu=""
case "$kernel" in
  Linux)
    have lspci && gpu=$(lspci 2>/dev/null | grep -Ei 'vga|3d controller' | head -2 | sed 's/^[0-9a-f:.]* //')
    ;;
  Darwin)
    gpu=$(system_profiler -detailLevel mini SPDisplaysDataType 2>/dev/null | awk -F': ' '/Chipset Model/{print $2; exit}')
    ;;
esac
[ -n "$gpu" ] && emit "gpu: $gpu"
have nvidia-smi && nvidia-smi -L 2>/dev/null | sed 's/^/nvidia: /'

emit ""
emit "## package managers"
for p in dnf yum apt-get zypper apk pacman brew port nix winget choco scoop; do
  have "$p" && emit "$p: present"
done
emit "(none listed above means: check platform docs before planning installs)"

emit ""
emit "## runtimes"
ver python3 python3 python py
ver pip3 pip3 pip
ver uv uv
pres conda conda
pres mamba mamba
ver node node
ver npm npm
pres bun bun
pres deno deno
pres java java
ver go go
ver rustc rustc
pres dotnet dotnet
pres R R
pres julia julia

emit ""
emit "## documents, math, slides"
ver quarto quarto
ver pandoc pandoc
ver pdflatex pdflatex
ver xelatex xelatex
ver typst typst
pres marp marp
pres mermaid mmdc
pres graphviz dot

emit ""
emit "## media and sources"
ver ffmpeg ffmpeg
ver yt-dlp yt-dlp
pres imagemagick magick convert

emit ""
emit "## graphics libraries (native rendering)"
if have pkg-config; then
  pkg-config --exists cairo 2>/dev/null && emit "cairo: present" || emit "cairo: missing"
  pkg-config --exists pangocairo 2>/dev/null && emit "pango: present" || emit "pango: missing"
else
  emit "pkg-config: missing (cannot verify cairo/pango)"
fi

emit ""
emit "## notebooks, containers, browsers, git"
pres jupyter jupyter
pres docker docker
pres podman podman
b=0
for n in google-chrome chromium chromium-browser firefox msedge; do
  have "$n" && { emit "browser: $n"; b=1; }
done
if [ "$kernel" = Darwin ]; then
  for app in "Google Chrome" Chromium Firefox Microsoft\ Edge; do
    [ -d "/Applications/$app.app" ] && { emit "browser: $app (app)"; b=1; }
  done
fi
[ "$b" -eq 0 ] && emit "browser: none detected"
ver git git
pres gh gh
pres ollama ollama
