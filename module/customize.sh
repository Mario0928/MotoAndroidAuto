#!/system/bin/sh
ui_print "- Installing Moto Android Auto Enabler..."
ui_print "- Checking if user-installed Android Auto exists..."

if pm list packages -3 2>/dev/null | grep -q "^package:com.google.android.projection.gearhead$"; then
    ui_print "! Notice: User-installed Android Auto detected."
    ui_print "! Uninstalling user copy so system priv-app stub takes over cleanly..."
    pm uninstall com.google.android.projection.gearhead >/dev/null 2>&1 || true
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
ui_print "- Done! Please reboot, then update Android Auto via Google Play Store."
