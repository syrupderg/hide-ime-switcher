# Hide the globe right away, without waiting for a reboot.
if [ -f "/data/adb/modules/$MODID/show_globe" ]; then
    # Updating: keep the choice made with the Action button.
    touch "$MODPATH/show_globe"
    ui_print "- The globe stays visible, as set with the Action button."
elif $BOOTMODE; then
    if sh "$MODPATH/globe.sh" hide; then
        ui_print "- Globe hidden. No reboot needed."
    else
        ui_print "! Could not hide the globe: this phone's navigation bar isn't supported."
    fi
fi
