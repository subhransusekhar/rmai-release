#!/bin/sh
# rmai upgrade persistence for reMarkable 2.
# Firmware updates are written to the inactive root partition (A/B), then u-boot's
# active_partition is switched to it. Once that switch has happened (update fully written),
# copy rmai's systemd units into the new root so rmai survives the reboot into it.
# Safe to run any time: it does nothing unless an update is staged and waiting for reboot.
# TARGET=<n> forces a partition number (for testing).
cur=$(sed -n 's/.*root=\/dev\/mmcblk2p\([0-9]\).*/\1/p' /proc/cmdline)
new=${TARGET:-$(fw_printenv active_partition 2>/dev/null | cut -d= -f2)}
[ -n "$cur" ] && [ -n "$new" ] && [ "$cur" != "$new" ] || exit 0

mnt=/tmp/rmai-newroot
mkdir -p "$mnt"
mount "/dev/mmcblk2p$new" "$mnt" || exit 0
trap 'sync; umount "$mnt"' EXIT
etc="$mnt/etc/systemd/system"
[ -d "$etc" ] || exit 0
[ -f "$etc/rmai.service" ] && cmp -s /etc/systemd/system/rmai.service "$etc/rmai.service" && exit 0

for u in rmai.service rmai-persist.service rmai-persist-check.service rmai-persist.timer; do
    cp /etc/systemd/system/$u "$etc/"
done
mkdir -p "$etc/multi-user.target.wants" "$etc/timers.target.wants"
ln -sf ../rmai.service "$etc/multi-user.target.wants/rmai.service"
ln -sf ../rmai-persist.service "$etc/multi-user.target.wants/rmai-persist.service"
ln -sf ../rmai-persist.timer "$etc/timers.target.wants/rmai-persist.timer"
# keep the SSH host key so clients don't see "REMOTE HOST IDENTIFICATION HAS CHANGED"
for d in /etc/dropbear /etc/ssh; do
    [ -d "$d" ] && [ -d "$mnt$d" ] && cp -p "$d"/*host*key* "$mnt$d/" 2>/dev/null
done
logger -t rmai "installed rmai into updated root partition $new"
echo "rmai: installed into partition $new"
