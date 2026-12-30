#!/system/bin/sh
echo "=== Moto Android Auto Status ==="
if [ -f "/product/priv-app/AndroidAutoStubPrebuilt/AndroidAutoStubPrebuilt.apk" ]; then
    echo "[OK] Stub mounted at /product/priv-app/AndroidAutoStubPrebuilt"
else
    echo "[WARN] Stub not mounted yet (reboot required)"
fi
echo ""
echo "Package path:"
pm path com.google.android.projection.gearhead 2>/dev/null || echo "(not registered yet)"
echo ""
echo "Role holders (SYSTEM_AUTOMOTIVE_PROJECTION):"
cmd role get-role-holders --user 0 android.app.role.SYSTEM_AUTOMOTIVE_PROJECTION 2>/dev/null || true
echo ""
if [ -f /data/adb/moto_aa_mount.log ]; then
    echo "Recent log:"
    tail -n 10 /data/adb/moto_aa_mount.log
fi
