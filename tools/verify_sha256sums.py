#!/usr/bin/env python3
"""Verify SHA256SUMS.txt against files in the repository."""
import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "SHA256SUMS.txt")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    if not os.path.exists(MANIFEST):
        print("ERROR: SHA256SUMS.txt not found")
        return 2
    total = bad = 0
    with open(MANIFEST, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 1)
            if len(parts) != 2:
                print("ERROR: bad line:", line)
                bad += 1
                continue
            expected, rel = parts
            rel = rel.strip().replace("\\", "/")
            path = os.path.join(ROOT, rel)
            total += 1
            if not os.path.exists(path):
                print("MISSING :", rel)
                bad += 1
                continue
            actual = sha256(path)
            if actual != expected.lower():
                print("MISMATCH:", rel)
                print("  expected:", expected.lower())
                print("  actual  :", actual)
                bad += 1
    print("%d/%d files OK" % (total - bad, total))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
