#!/system/bin/sh
MODDIR=${0%/*}
LOG=/data/adb/moto_aa_mount.log

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [service] $*" >> "$LOG"
}

# Wait until Android finishes booting
COUNT=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$COUNT" -lt 60 ]; do
    sleep 2
    COUNT=$((COUNT + 1))
done
sleep 5

PKG="com.google.android.projection.gearhead"
if pm path "$PKG" >/dev/null 2>&1; then
    log "Detected $PKG: $(pm path "$PKG" | tr '\n' ' ')"
    # Ensure SYSTEM_AUTOMOTIVE_PROJECTION role is bound to Android Auto on primary user 0
    cmd role add-role-holder --user 0 android.app.role.SYSTEM_AUTOMOTIVE_PROJECTION "$PKG" 1 >/dev/null 2>&1 \
        && log "Bound SYSTEM_AUTOMOTIVE_PROJECTION role to $PKG" \
        || log "Role bind skipped or already active"
    # Keep Android Auto out of Doze restriction
    dumpsys deviceidle whitelist +"$PKG" >/dev/null 2>&1
    log "Whitelisted $PKG in deviceidle"
else
    log "WARNING: $PKG not found by PackageManager after boot"
fi
