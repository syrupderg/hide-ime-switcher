#!/system/bin/sh
# Hide the globe at every boot, unless it was turned back on with the Action button.
MODDIR=${0%/*}
[ -f "$MODDIR/show_globe" ] && exit 0
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 1; done
if sh "$MODDIR/globe.sh" hide; then
    log -t HideIme "globe hidden at boot"
else
    log -t HideIme "could not hide the globe"
fi
