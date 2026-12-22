#!/bin/sh
python3 -c '
import zlib, struct
w, h = 1920, 1080
rows = []
for y in range(h):
    r = int(13 + (y / h) * 33)
    g = int(9 + (y / h) * 12)
    b = int(23 + (y / h) * 69)
    rows.append(b"\x00" + bytes([r, g, b]) * w)
raw = b"".join(rows)
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 1)) + chunk(b"IEND", b"")
open("/tmp/violet-wall.png", "wb").write(png)
'
pcmanfm --desktop --profile default &
picom -b &
tint2 &
nm-applet &
xsetroot -cursor_name left_ptr &
exec openbox-session
