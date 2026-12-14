#!/sbin/sh
#
# Prepara davinci para el instalador DSP/Super de HyperOS 4:
#   - crea /dev/block/by-name/super -> system
#   - define ro.boot.force_super_partition=system
#   - escribe super_dummy.img en la particion system
#   - verifica el magic de liblp
#

LOG=/tmp/prep.log
exec >>"$LOG" 2>&1

echo "=========================================="
echo "prep $(date)"
echo "cmdline: $(cat /proc/cmdline)"
echo "slot_suffix=$(getprop ro.boot.slot_suffix)"
echo "bootconfig:"
cat /proc/bootconfig 2>/dev/null | head -40
echo "------------------------------------------"
echo "by-name:"
ls -l /dev/block/by-name/ | head -80
echo "Tamanos (bytes):"
for p in system vendor cust; do
    echo -n "$p: "
    blockdev --getsize64 /dev/block/by-name/$p 2>/dev/null || echo "?"
done
echo "------------------------------------------"

if [ ! -b /dev/block/by-name/system ]; then
    echo "ERROR: /dev/block/by-name/system no existe o no es un block device"
    cp "$LOG" /sdcard/prep.log 2>/dev/null
    exit 1
fi

echo "Creando alias super -> system"
rm -f /dev/block/by-name/super
ln -s /dev/block/by-name/system /dev/block/by-name/super
ls -l /dev/block/by-name/super
if [ -b /dev/block/by-name/super ]; then
    echo "alias super: OK"
else
    echo "alias super: ERROR (no resuelve a block device)"
fi
echo "------------------------------------------"

echo "Definiendo props"
setprop ro.boot.force_super_partition system
setprop ro.boot.super_partition system
echo "force_super_partition=$(getprop ro.boot.force_super_partition)"
echo "super_partition=$(getprop ro.boot.super_partition)"
echo "------------------------------------------"

echo "Escribiendo super_dummy.img en system"
dd if=/tmp/super_dummy.img of=/dev/block/by-name/system bs=1024
RC=$?
sync
echo "dd exit=$RC"
echo "------------------------------------------"

echo "Magic liblp via /dev/block/by-name/super (offset 12288):"
dd if=/dev/block/by-name/super bs=1 skip=12288 count=4 2>/dev/null | od -A n -t x1
echo "Magic liblp directo en system (offset 12288):"
dd if=/dev/block/by-name/system bs=1 skip=12288 count=4 2>/dev/null | od -A n -t x1
echo "Geometria liblp via super (offset 4096):"
dd if=/dev/block/by-name/super bs=1 skip=4096 count=4 2>/dev/null | od -A n -t x1
echo "=========================================="
echo "FIN PREP"

cp "$LOG" /sdcard/prep.log 2>/dev/null
