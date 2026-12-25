#!/bin/bash
set -e
pacman -Syu --noconfirm archiso python
cp -r /usr/share/archiso/configs/releng /tmp/violet-profile
cp /repo/archiso/packages.x86_64 /tmp/violet-profile/packages.x86_64
cp -r /repo/archiso/airootfs/* /tmp/violet-profile/airootfs/
rm -f /tmp/violet-profile/airootfs/etc/gtk-3.0/im-multipress.conf /tmp/violet-profile/airootfs/usr/share/xgreeters/lightdm-gtk-greeter.desktop /tmp/violet-profile/airootfs/etc/xdg/libfm/libfm.conf
if [ -f /tmp/violet-profile/airootfs/etc/mkinitcpio.conf.d/archiso.conf ]; then
  sed -i 's/HOOKS=(base udev/HOOKS=(base udev plymouth/' /tmp/violet-profile/airootfs/etc/mkinitcpio.conf.d/archiso.conf
fi
python3 - << 'PY'
import zlib, struct, os
def save(p, w, h, rows):
    raw = b"".join(rows)
    chk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    open(p, "wb").write(b"\x89PNG\r\n\x1a\n" + chk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chk(b"IDAT", zlib.compress(raw, 6)) + chk(b"IEND", b""))
d = "/tmp/violet-profile/airootfs/usr/share/plymouth/themes/violet-minimal"; os.makedirs(d, exist_ok=True)
rows = []
for y in range(220):
    r = bytearray(b"\x00")
    for x in range(220):
        dist = abs(x - 110) + abs(y - 110); vx, vy = abs(x - 110), y - 76
        if 84 <= dist <= 92: r.extend((124, 93, 250, 255))
        elif dist < 84: r.extend((237, 233, 254, 255) if (0 <= vy <= 72 and abs(vx - (72 - vy) * 0.52) <= 6.5) else (24, 20, 36, 255))
        else: r.extend((0, 0, 0, 0))
    rows.append(bytes(r))
save(f"{d}/logo.png", 220, 220, rows)
save(f"{d}/bar_bg.png", 260, 6, [b"\x00" + bytes((38, 32, 56, 255)) * 260 for _ in range(6)])
save(f"{d}/bar_fg.png", 260, 6, [b"\x00" + bytes((139, 92, 246, 255)) * 260 for _ in range(6)])
save("/tmp/violet-profile/syslinux/splash.png", 640, 480, [b"\x00" + bytes((18, 16, 26, 255)) * 640 for _ in range(480)])
PY
printf '\nrm -rf /usr/lib/firmware/{netronome,liquidio,mellanox,qed,cxgb4,bnx2x}\npasswd -d root\npasswd -d violet\nchown -R 1000:1000 /home/violet\nchmod +x /etc/lightdm/Xsession /usr/local/bin/violet-* /usr/local/bin/game-opt\n' >> /tmp/violet-profile/airootfs/root/customize_airootfs.sh
chmod +x /tmp/violet-profile/airootfs/root/customize_airootfs.sh
echo "violet:x:1000:1000:VIOLET Live User:/home/violet:/bin/bash" >> /tmp/violet-profile/airootfs/etc/passwd
echo "violet:x:1000:" >> /tmp/violet-profile/airootfs/etc/group
echo "autologin:x:969:violet" >> /tmp/violet-profile/airootfs/etc/group
echo "violet::19000:0:99999:7:::" >> /tmp/violet-profile/airootfs/etc/shadow
mkdir -p /tmp/violet-profile/airootfs/home && cp -r /tmp/violet-profile/airootfs/etc/skel /tmp/violet-profile/airootfs/home/violet
chown -R 1000:1000 /tmp/violet-profile/airootfs/home/violet
mkdir -p /tmp/violet-profile/airootfs/etc/sudoers.d /tmp/violet-profile/airootfs/etc/pam.d /tmp/violet-profile/airootfs/etc/lightdm
echo "violet ALL=(ALL) NOPASSWD: ALL" > /tmp/violet-profile/airootfs/etc/sudoers.d/violet && chmod 440 /tmp/violet-profile/airootfs/etc/sudoers.d/*
printf 'auth sufficient pam_permit.so\naccount sufficient pam_permit.so\npassword sufficient pam_permit.so\nsession sufficient pam_permit.so\n' | tee /tmp/violet-profile/airootfs/etc/pam.d/lightdm-autologin /tmp/violet-profile/airootfs/etc/pam.d/lightdm >/dev/null
rm -rf /tmp/violet-profile/airootfs/etc/systemd/system/getty@tty1.service.d
printf '[Seat:*]\nautologin-user=violet\nautologin-user-timeout=0\nautologin-session=violet\nuser-session=violet\nsession-wrapper=/bin/sh\ngreeter-session=lightdm-gtk-greeter\n' > /tmp/violet-profile/airootfs/etc/lightdm/lightdm.conf
ln -sf /usr/lib/systemd/system/lightdm.service /tmp/violet-profile/airootfs/etc/systemd/system/display-manager.service
ln -sf /usr/lib/systemd/system/NetworkManager.service /tmp/violet-profile/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service
ln -sf /usr/lib/systemd/system/ufw.service /tmp/violet-profile/airootfs/etc/systemd/system/multi-user.target.wants/ufw.service
python3 - << 'PY'
import re, os
gp = "/tmp/violet-profile/grub/grub.cfg"; og = open(gp).read()
ll = re.search(r'^\s*linux\s+.*$', og, re.M).group(0).strip() + " quiet splash loglevel=3 rd.udev.log_level=3 vt.global_cursor_default=0"
il = re.search(r'^\s*initrd\s+.*$', og, re.M).group(0).strip()
open(gp, "w").write(f'insmod all_video\ninsmod gfxterm\nterminal_output gfxterm\nset default=0\nset timeout=5\nset menu_color_normal=light-magenta/black\nset menu_color_highlight=white/magenta\nmenuentry "Try VIOLET-ARCH" {{\n {ll}\n {il}\n}}\nmenuentry "Reboot" {{ reboot }}\nmenuentry "Shutdown" {{ halt }}\n')
sc = "/tmp/violet-profile/syslinux/archiso_sys-linux.cfg"; os_txt = open(sc).read()
km, im, am = re.search(r'^\s*LINUX\s+.*$', os_txt, re.M), re.search(r'^\s*INITRD\s+.*$', os_txt, re.M), re.search(r'^\s*APPEND\s+.*$', os_txt, re.M)
if km and im and am:
    open(sc, "w").write(f"LABEL violet\nMENU LABEL Try VIOLET-ARCH\n{km.group(0).strip()}\n{im.group(0).strip()}\n{am.group(0).strip()} quiet splash loglevel=3 vt.global_cursor_default=0\nLABEL reboot\nMENU LABEL Reboot\nCOM32 reboot.c32\nLABEL poweroff\nMENU LABEL Shutdown\nCOM32 poweroff.c32\n")
sm = "/tmp/violet-profile/syslinux/archiso_sys.cfg"
if os.path.exists(sm): open(sm, "w").write("UI vesamenu.c32\nMENU TITLE VIOLET-ARCH\nMENU COLOR border 30;44 #40362a54 #00000000 std\nMENU COLOR title 1;36;44 #ffc4b5fd #00000000 std\nMENU COLOR sel 7;37;40 #ffffffff #ff7c5dfa all\nMENU COLOR unsel 37;44 #ffede9fe #00000000 std\nTIMEOUT 50\nDEFAULT violet\nMENU BACKGROUND splash.png\nINCLUDE archiso_sys-linux.cfg\n")
PY
sed -i 's/iso_name="archlinux"/iso_name="violet-arch"/;s/iso_label="ARCH_/iso_label="VIOLET_/;s/-Xcompression-level 15/-Xcompression-level 10/g' /tmp/violet-profile/profiledef.sh
echo 'PRETTY_NAME="VIOLET-ARCH"' > /tmp/violet-profile/airootfs/etc/os-release
mkarchiso -v -w /tmp/work -o /out /tmp/violet-profile
mv -f /out/*.iso /out/VIOLET-ARCH-Stable-v1.0.0.iso
