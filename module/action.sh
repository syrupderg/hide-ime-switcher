#!/system/bin/sh
# Action button: turn the globe off or on. The choice is kept after a reboot.
MODDIR=${0%/*}
if sh "$MODDIR/globe.sh" status; then
    touch "$MODDIR/show_globe"
    sh "$MODDIR/globe.sh" show && echo "Globe is visible again."
else
    rm -f "$MODDIR/show_globe"
    if sh "$MODDIR/globe.sh" hide; then
        echo "Globe is hidden."
    else
        echo "Could not hide the globe: this phone's navigation bar isn't supported."
    fi
fi
