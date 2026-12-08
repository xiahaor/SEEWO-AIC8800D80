#!/usr/bin/env python3
"""Verify the checksum manifest and build the release zip from repo files.

Usage:
    python3 tools/pack.py            # verify + build dist/<package>.zip
    python3 tools/pack.py --update   # regenerate SHA256SUMS.txt, then build
    python3 tools/pack.py --original <path-to-original.zip>
"""
import hashlib
import os
import shutil
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PKG_NAME = "希沃MT61A-SHH_无线驱动_v2_2026-12-08"
ASSET_NAME = "SEEWO-MT61A-SHH_AIC8800_driver_v2_2026-12-08.zip"
OPTIONAL_ASSET = "AIC8800D80_original-package_20241114.zip"
MANIFEST = os.path.join(ROOT, "SHA256SUMS.txt")
DIST = os.path.join(ROOT, "dist")

PACKAGE_FILES = [
    "一键安装.cmd",
    "检查状态.cmd",
    "卸载驱动.cmd",
    "README.txt",
    "版本记录.txt",
    "SHA256SUMS.txt",
]
PACKAGE_DIRS = ["驱动"]
# 驱动/ 下的说明文件只在仓库中展示，不进入发布包
SKIP_DRIVER_FILES = {"README.md", "NOTICE.md", "LICENSE"}


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def collect():
    files = []
    for name in PACKAGE_FILES:
        path = os.path.join(ROOT, name)
        if not os.path.exists(path):
            raise SystemExit("missing file: " + name)
        files.append(name)
    for d in PACKAGE_DIRS:
        base = os.path.join(ROOT, d)
        for dirpath, _dirnames, filenames in os.walk(base):
            for fn in filenames:
                if fn in SKIP_DRIVER_FILES:
                    continue
                full = os.path.join(dirpath, fn)
                files.append(os.path.relpath(full, ROOT).replace(os.sep, "\\"))
    return files


def update_manifest(files):
    lines = []
    for rel in sorted(files):
        if rel == "SHA256SUMS.txt":
            continue
        full = os.path.join(ROOT, rel.replace("\\", os.sep))
        lines.append("%s  %s" % (sha256(full), rel))
    with open(MANIFEST, "w", encoding="utf-8", newline="\r\n") as f:
        f.write("\n".join(lines) + "\n")
    print("updated SHA256SUMS.txt (%d files)" % len(lines))


def verify(files):
    bad = 0
    with open(MANIFEST, encoding="utf-8") as f:
        lines = [line.strip() for line in f if line.strip()]
    expected = {}
    for line in lines:
        parts = line.split(None, 1)
        if len(parts) != 2:
            print("bad line:", line)
            bad += 1
            continue
        expected[parts[1].strip()] = parts[0].lower()
    for rel in files:
        if rel == "SHA256SUMS.txt":
            continue
        full = os.path.join(ROOT, rel.replace("\\", os.sep))
        if rel not in expected:
            print("not in manifest:", rel)
            bad += 1
        elif sha256(full) != expected[rel]:
            print("hash mismatch:", rel)
            bad += 1
    for rel in expected:
        if rel not in files:
            print("manifest entry has no file:", rel)
            bad += 1
    return bad


def build(files):
    os.makedirs(DIST, exist_ok=True)
    out = os.path.join(DIST, ASSET_NAME)
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in files:
            full = os.path.join(ROOT, rel.replace("\\", os.sep))
            arc = PKG_NAME + "/" + rel.replace("\\", "/")
            info = zipfile.ZipInfo(arc, date_time=(2026, 12, 8, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            with open(full, "rb") as f:
                z.writestr(info, f.read())
    print("built:", out, "(%d files, %d bytes)" % (len(files), os.path.getsize(out)))
    return out


def main(argv):
    update = "--update" in argv
    original = None
    if "--original" in argv:
        original = argv[argv.index("--original") + 1]
    files = collect()
    if update:
        update_manifest(files)
    bad = verify(files)
    if bad:
        print("checksum verification failed (%d problems); use --update to regenerate" % bad)
        return 1
    out = build(files)
    print("sha256:", sha256(out))
    if original:
        dst = os.path.join(DIST, OPTIONAL_ASSET)
        shutil.copyfile(original, dst)
        print("copied original:", dst)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
