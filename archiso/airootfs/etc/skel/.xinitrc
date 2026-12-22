#!/bin/sh
picom -b &
tint2 &
nm-applet &
exec openbox-session
