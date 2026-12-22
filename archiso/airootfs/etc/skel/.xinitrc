#!/bin/sh
python3 -c '
import zlib, struct
w, h = 1920, 1080
rows = []
for y in range(h):
    r = int(16 + (y / h) * 14)
    g = int(14 + (y / h) * 10)
    b = int(24 + (y / h) * 24)
    rows.append(b"\x00" + bytes([r, g, b]) * w)
raw = b"".join(rows)
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 1)) + chunk(b"IEND", b"")
open("/tmp/violet-wall.png", "wb").write(png)
'
xsetroot -cursor_name left_ptr &
pcmanfm --desktop --profile default &
picom -b &
tint2 &
nm-applet &
exec openbox-session
