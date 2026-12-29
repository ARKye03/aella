#!/usr/bin/env bash
# Regenerates the png, icns and ico icons from aella-desktop/assets/icon.svg.
# Needs rsvg-convert, ImageMagick and python3.
set -euo pipefail
cd "$(dirname "$0")/../aella-desktop/assets"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for size in 16 32 48 64 128 256 512 1024; do
  rsvg-convert -w "$size" -h "$size" icon.svg -o "$tmp/$size.png"
done
cp "$tmp/256.png" icon.png
magick "$tmp"/{16,32,48,64,128,256}.png aellaWindowsIcon.ico

python3 - "$tmp" aella.icns <<'PY'
import struct, sys
from pathlib import Path

tmp, out = Path(sys.argv[1]), Path(sys.argv[2])
types = [("ic11", 32), ("ic12", 64), ("ic07", 128), ("ic13", 256),
         ("ic08", 256), ("ic14", 512), ("ic09", 512), ("ic10", 1024)]
body = b""
for kind, size in types:
    png = (tmp / f"{size}.png").read_bytes()
    body += kind.encode() + struct.pack(">I", len(png) + 8) + png
out.write_bytes(b"icns" + struct.pack(">I", len(body) + 8) + body)
PY
