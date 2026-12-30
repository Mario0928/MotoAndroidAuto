#!/system/bin/sh
MODDIR=${0%/*}
LOG=/data/adb/moto_aa_mount.log

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [post-fs-data] $*" >> "$LOG"
}

: > "$LOG"
log "Starting Moto Android Auto mount (MODDIR=$MODDIR)"

# If a metamodule (e.g. meta-overlayfs) already mounted the stub, skip manual overlay.
if [ -f "/product/priv-app/AndroidAutoStubPrebuilt/AndroidAutoStubPrebuilt.apk" ]; then
    log "AndroidAutoStubPrebuilt already present in /product/priv-app; skipping manual overlay."
    exit 0
fi

if [ -d "$MODDIR/product" ]; then
    PROD_ROOT="$MODDIR/product"
else
    PROD_ROOT="$MODDIR/system/product"
fi
SRC_PRIV="$PROD_ROOT/priv-app"
SRC_PERM="$PROD_ROOT/etc/permissions"
SRC_SYSC="$PROD_ROOT/etc/sysconfig"

if [ ! -f "$SRC_PRIV/AndroidAutoStubPrebuilt/AndroidAutoStubPrebuilt.apk" ]; then
    log "ERROR: Stub APK missing in $SRC_PRIV"
    exit 0
fi

STAGE="/dev/.moto_aa_stage"
mkdir -p "$STAGE"
mount -t tmpfs -o mode=0755,size=24m tmpfs "$STAGE" || {
    log "ERROR: Failed to mount tmpfs at $STAGE"
    exit 0
}

mkdir -p "$STAGE/priv-app" "$STAGE/permissions" "$STAGE/sysconfig"
cp -a "$SRC_PRIV/." "$STAGE/priv-app/"
cp -a "$SRC_PERM/." "$STAGE/permissions/"
cp -a "$SRC_SYSC/." "$STAGE/sysconfig/"

chown -R 0:0 "$STAGE"
find "$STAGE" -type d -exec chmod 0755 {} +
find "$STAGE" -type f -exec chmod 0644 {} +
chcon -R u:object_r:system_file:s0 "$STAGE"
mount -o remount,ro "$STAGE" 2>/dev/null

mount -t overlay KSU -o ro,lowerdir="$STAGE/priv-app:/product/priv-app" /product/priv-app \
    && log "Mounted /product/priv-app overlay OK" \
    || log "ERROR: Failed to mount /product/priv-app overlay"

mount -t overlay KSU -o ro,lowerdir="$STAGE/permissions:/product/etc/permissions" /product/etc/permissions \
    && log "Mounted /product/etc/permissions overlay OK" \
    || log "ERROR: Failed to mount /product/etc/permissions overlay"

mount -t overlay KSU -o ro,lowerdir="$STAGE/sysconfig:/product/etc/sysconfig" /product/etc/sysconfig \
    && log "Mounted /product/etc/sysconfig overlay OK" \
    || log "ERROR: Failed to mount /product/etc/sysconfig overlay"
