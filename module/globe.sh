#!/system/bin/sh
# Usage: globe.sh hide|show|status
#
# SystemUI builds the 3-button navigation bar from a text resource such as
#   left[.5W],recent[1WC];home;back[1WC],right[.5W]
# where "right" holds the globe and the accessibility button. Hiding replaces it
# with an empty "space" of the same width, so the other buttons don't move.
# The change is instant and temporary: a reboot clears it.

UI=com.android.systemui
LAYOUTS="config_navBarLayout config_navBarLayout_reverse"  # one per button order

hide() {
    for name in $LAYOUTS; do
        old="$(cmd overlay lookup $UI $UI:string/$name 2>/dev/null)"
        new="$(echo "$old" | sed 's/right\[/space[/')"
        # Skip if the layout is missing, different or already changed.
        [ "$new" = "$old" ] && continue
        cmd overlay fabricate --target $UI --name "HideIme_$name" $UI:string/$name string "$new" &&
            cmd overlay enable --user 0 "com.android.shell:HideIme_$name"
    done
    hidden
}

show() {
    for name in $LAYOUTS; do
        cmd overlay disable --user 0 "com.android.shell:HideIme_$name" 2>/dev/null
    done
    ! hidden
}

hidden() { cmd overlay list $UI | grep -qF '[x] com.android.shell:HideIme_'; }

case "$1" in
    hide) hide ;;
    show) show ;;
    status) hidden ;;
    *) echo "usage: globe.sh hide|show|status"; exit 2 ;;
esac
