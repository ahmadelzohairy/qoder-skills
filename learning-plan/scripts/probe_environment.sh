#!/usr/bin/env bash
# Read-only capability report for planning a study setup. No installs, no sudo.
# Usage: probe_environment.sh [out.txt]
set -u

out="${1:-}"
[ -n "$out" ] && exec >"$out"

emit() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
ver() { # label command
  if have "$2"; then
    v=$(timeout 2 "$2" --version 2>&1 | head -1)
    emit "$1: ${v:-present}"
  else
    emit "$1: missing"
  fi
}
pres() { # label command
  have "$2" && emit "$1: present" || emit "$1: missing"
}

emit "# environment probe — $(date -u +%Y-%m-%dT%H:%MZ)"
emit "host: $(uname -srm)"
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  emit "os: ${PRETTY_NAME:-unknown}"
fi
emit "ram_gb: $(( $(awk '/MemTotal/{print $2}' /proc/meminfo) / 1024 / 1024 ))"
emit "cores: $(nproc 2>/dev/null || echo '?')"
emit "disk_home_free: $(df -h "$HOME" 2>/dev/null | awk 'NR==2{print $4}')"
emit "disk_tmp_free: $(df -h /tmp 2>/dev/null | awk 'NR==2{print $4}')"
if sudo -n true 2>/dev/null; then
  emit "sudo: passwordless"
else
  emit "sudo: no (user-space installs only)"
fi
if have lspci; then
  gpu=$(lspci 2>/dev/null | grep -Ei 'vga|3d controller' | head -2 | sed 's/^[0-9a-f:.]* //')
  emit "gpu: ${gpu:-none detected}"
fi
have nvidia-smi && nvidia-smi -L 2>/dev/null | sed 's/^/nvidia: /' || true
emit ""
emit "## package managers"
for p in dnf apt-get pacman brew nix; do pres "$p" "$p"; done
emit ""
emit "## runtimes"
ver python3 python3
pres pip3 pip3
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
ver typst typst
pres marp marp
pres mermaid mmdc
pres graphviz dot
emit ""
emit "## media and sources"
ver ffmpeg ffmpeg
ver yt-dlp yt-dlp
pres imagemagick magick
pres imagemagick-legacy convert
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
pres chrome google-chrome
pres chromium chromium
pres firefox firefox
ver git git
pres gh gh
pres ollama ollama
