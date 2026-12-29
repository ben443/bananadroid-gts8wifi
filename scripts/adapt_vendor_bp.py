#!/usr/bin/env python3
"""
Adapt vendor/samsung/gts8wifi (LineageOS 22.2 / Android 15) for BananaDroid 14.

BananaDroid 14 (android-14.0.0_r25) Soong predates the `install_symlink` module
type. This script idempotently removes `install_symlink` blocks from
vendor/samsung/gts8wifi/Android.bp and strips their module names from
vendor/samsung/gts8wifi/gts8wifi-vendor.mk. The equivalent Adreno EGL symlinks
are installed via device/samsung/gts8wifi/Android.mk instead.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path


INSTALL_SYMLINK_BLOCK_RE = re.compile(
    r"install_symlink\s*\{[^{}]*?\}\s*\n?",
    re.MULTILINE,
)

NAME_RE = re.compile(r'name:\s*"([^"]+)"')


def adapt_android_bp(bp_path: Path, dry_run: bool = False) -> list[str]:
    text = bp_path.read_text(encoding="utf-8")
    removed_names: list[str] = []

    def _collect_and_strip(match: re.Match[str]) -> str:
        block = match.group(0)
        name_match = NAME_RE.search(block)
        if name_match:
            removed_names.append(name_match.group(1))
        return ""

    new_text = INSTALL_SYMLINK_BLOCK_RE.sub(_collect_and_strip, text)
    if new_text != text and not dry_run:
        bp_path.write_text(new_text, encoding="utf-8")
    return removed_names


def adapt_vendor_mk(mk_path: Path, module_names: list[str], dry_run: bool = False) -> list[str]:
    if not module_names:
        return []

    lines = mk_path.read_text(encoding="utf-8").splitlines(keepends=True)
    targets = set(module_names)
    removed_lines: list[str] = []
    kept_lines: list[str] = []

    for line in lines:
        stripped = line.strip().rstrip("\\").strip()
        if stripped in targets:
            removed_lines.append(stripped)
            continue
        kept_lines.append(line)

    if removed_lines:
        # Clean up any trailing backslash on the previous line if the removed
        # module was the last item in a PRODUCT_PACKAGES block, and drop any
        # PRODUCT_PACKAGES += header that became completely empty.
        fixed_lines: list[str] = []
        for idx, line in enumerate(kept_lines):
            next_is_blank_or_eof = idx + 1 >= len(kept_lines) or kept_lines[idx + 1].strip() == ""
            if next_is_blank_or_eof and line.rstrip().endswith("\\"):
                line = re.sub(r"\s*\\\s*$", "\n", line)
                if re.match(r"^\s*PRODUCT_PACKAGES\s*\+=\s*$", line):
                    continue
            fixed_lines.append(line)

        if not dry_run:
            mk_path.write_text("".join(fixed_lines).rstrip() + "\n", encoding="utf-8")

    return removed_lines


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Remove Android 15-only install_symlink modules from vendor/samsung/gts8wifi."
    )
    parser.add_argument(
        "vendor_dir",
        type=Path,
        help="Path to vendor/samsung/gts8wifi directory",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Report changes without modifying files",
    )
    args = parser.parse_args()

    bp_path = args.vendor_dir / "Android.bp"
    mk_path = args.vendor_dir / "gts8wifi-vendor.mk"

    if not bp_path.is_file():
        print(f"ERROR: Missing {bp_path}", file=sys.stderr)
        return 1
    if not mk_path.is_file():
        print(f"ERROR: Missing {mk_path}", file=sys.stderr)
        return 1

    removed_bp = adapt_android_bp(bp_path, dry_run=args.dry_run)
    if not removed_bp:
        print("vendor/samsung/gts8wifi/Android.bp already adapted (no install_symlink blocks found).")
        return 0

    removed_mk = adapt_vendor_mk(mk_path, removed_bp, dry_run=args.dry_run)
    prefix = "[dry-run] " if args.dry_run else ""
    print(f"{prefix}Removed {len(removed_bp)} install_symlink block(s) from {bp_path.name}: {', '.join(removed_bp)}")
    print(f"{prefix}Removed {len(removed_mk)} package reference(s) from {mk_path.name}: {', '.join(removed_mk)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
