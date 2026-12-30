import os
import shutil
import zipfile

ROOT = r"D:\Gemini\MotoAndroidAuto"
MOD_DIR = os.path.join(ROOT, "module")
DIST_DIR = os.path.join(ROOT, "dist")
CACHE_ZIP = os.path.join(ROOT, "cache", "aa4mg-v0.6.4.zip")
STUB_SRC = os.path.join(
    ROOT, "cache", "extracted", "system", "product", "priv-app",
    "AndroidAutoStubPrebuilt", "AndroidAutoStubPrebuilt.apk"
)
STUB_DST = os.path.join(
    MOD_DIR, "system", "product", "priv-app",
    "AndroidAutoStubPrebuilt", "AndroidAutoStubPrebuilt.apk"
)
OUT_ZIP = os.path.join(DIST_DIR, "MotoAndroidAuto-v1.0.0-ksu.zip")

os.makedirs(os.path.dirname(STUB_DST), exist_ok=True)
os.makedirs(DIST_DIR, exist_ok=True)
shutil.copy2(STUB_SRC, STUB_DST)

# Copy standard Magisk/KSU update-binary and updater-script from cache zip
meta_dir = os.path.join(MOD_DIR, "META-INF", "com", "google", "android")
os.makedirs(meta_dir, exist_ok=True)
with zipfile.ZipFile(CACHE_ZIP, "r") as zsrc:
    for rel in (
        "META-INF/com/google/android/update-binary",
        "META-INF/com/google/android/updater-script",
    ):
        data = zsrc.read(rel).replace(b"\r\n", b"\n")
        dst = os.path.join(MOD_DIR, *rel.split("/"))
        with open(dst, "wb") as f:
            f.write(data)

TEXT_EXTS = (".sh", ".prop", ".xml")

with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zout:
    for dirpath, _, filenames in os.walk(MOD_DIR):
        for fn in sorted(filenames):
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, MOD_DIR).replace("\\", "/")
            with open(full, "rb") as f:
                data = f.read()
            if fn.endswith(TEXT_EXTS) or fn in ("update-binary", "updater-script"):
                data = data.replace(b"\r\n", b"\n")
            zi = zipfile.ZipInfo(rel)
            zi.compress_type = (
                zipfile.ZIP_STORED if fn.endswith(".apk") else zipfile.ZIP_DEFLATED
            )
            if fn.endswith(".sh") or fn == "update-binary":
                zi.external_attr = 0o100755 << 16
            else:
                zi.external_attr = 0o100644 << 16
            zout.writestr(zi, data)

print(f"Built: {OUT_ZIP} ({os.path.getsize(OUT_ZIP)} bytes)")
with zipfile.ZipFile(OUT_ZIP, "r") as zchk:
    assert zchk.testzip() is None, "ZIP integrity check failed!"
    for info in zchk.infolist():
        print(f"  {info.filename:82s} {info.file_size:>9d} B")
