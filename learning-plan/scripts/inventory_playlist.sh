#!/usr/bin/env bash
# Inventory a video playlist into a markdown table without downloading media.
# Usage: inventory_playlist.sh <playlist-url-or-id> [out.md]
# Env: YTDLP=/path/to/yt-dlp to override binary discovery.
set -u

usage() { echo "usage: $(basename "$0") <playlist-url-or-id> [out.md]" >&2; exit 2; }
[ $# -ge 1 ] || usage
url="$1"
out="${2:-playlist.md}"

ytdlp="${YTDLP:-}"
if [ -z "$ytdlp" ]; then
  for c in "$HOME/.local/bin/yt-dlp" "$(command -v yt-dlp 2>/dev/null)"; do
    [ -n "$c" ] && [ -x "$c" ] && { ytdlp="$c"; break; }
  done
fi
if [ -z "$ytdlp" ]; then
  echo "error: yt-dlp not found; install with: pip install --user yt-dlp" >&2
  exit 1
fi

tmp=$(mktemp) || { echo "error: mktemp failed" >&2; exit 1; }
trap 'rm -f "$tmp"' EXIT

"$ytdlp" --flat-playlist --no-warnings -J "$url" >"$tmp" 2>/dev/null || {
  echo "error: playlist inventory failed (check the URL)" >&2
  exit 1
}

python3 - "$tmp" "$out" <<'PY'
import json, sys

src, out = sys.argv[1], sys.argv[2]
try:
    data = json.load(open(src))
except Exception as exc:
    print(f"error: invalid playlist JSON: {exc}", file=sys.stderr)
    sys.exit(1)

entries = [e for e in (data.get("entries") or []) if e and e.get("id")]

def fmt(seconds):
    if not seconds:
        return "?"
    seconds = int(seconds)
    return f"{seconds // 3600}h{(seconds % 3600) // 60:02d}m" if seconds >= 3600 else f"{seconds // 60}m"

total = sum(int(e.get("duration") or 0) for e in entries)
title = data.get("title") or "(untitled)"
channel = data.get("channel") or data.get("uploader") or "?"

lines = [
    f"# {title}",
    "",
    f"- channel: {channel}",
    f"- entries: {len(entries)}",
    f"- total: {fmt(total)}",
    "- note: flat listing is usually newest-first; reorder to course order before planning",
    "",
    "| # | duration | id | title |",
    "|---|---|---|---|",
]
for i, e in enumerate(entries, 1):
    t = (e.get("title") or "").replace("|", r"\|").replace("\n", " ")
    lines.append(f"| {i:02d} | {fmt(e.get('duration'))} | {e.get('id')} | {t} |")

open(out, "w").write("\n".join(lines) + "\n")
print(f"wrote {out}: {len(entries)} entries, total {fmt(total)}")
PY
