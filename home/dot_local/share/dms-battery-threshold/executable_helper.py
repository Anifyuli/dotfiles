#!/usr/bin/python3
"""Apply the DMS battery charge threshold from settings.json to sysfs."""

import argparse
import json
import os
import sys
import time
from pathlib import Path

DEFAULT_SETTINGS = Path("/home/anifyuli/.config/dms/settings.json")
DEFAULT_SYSFS = Path("/sys/class/power_supply")
THRESHOLD_FILES = ("charge_control_end_threshold", "charge_stop_threshold")
MIN_LIMIT = 50
MAX_LIMIT = 100
RETRY_SECONDS = 5.0
RETRY_INTERVAL = 0.5


def build_parser():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--settings", type=Path, help="settings.json override (dry-run only)")
    parser.add_argument("--sysfs", type=Path, help="power_supply root override (dry-run only)")
    parser.add_argument("--dry-run", action="store_true", help="print actions without writing")
    return parser


def read_limit(settings_path):
    try:
        data = json.loads(settings_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"cannot read {settings_path}: {exc}") from exc

    value = data.get("batteryChargeLimit")
    if isinstance(value, bool) or not isinstance(value, (int, float)) or int(value) != value:
        raise ValueError("batteryChargeLimit must be an integer percentage")
    value = int(value)
    if not MIN_LIMIT <= value <= MAX_LIMIT:
        raise ValueError(f"batteryChargeLimit must be between {MIN_LIMIT} and {MAX_LIMIT}")
    return value


def find_targets(sysfs_root):
    targets = []
    for battery in sorted(sysfs_root.glob("BAT*")):
        for name in THRESHOLD_FILES:
            attr = battery / name
            if attr.is_file():
                targets.append(attr)
    return targets


def main():
    parser = build_parser()
    args = parser.parse_args()

    if (args.settings is not None or args.sysfs is not None) and not args.dry_run:
        parser.error("--settings/--sysfs are only allowed with --dry-run")

    settings_path = args.settings or DEFAULT_SETTINGS
    sysfs_root = args.sysfs or DEFAULT_SYSFS

    try:
        limit = read_limit(settings_path)
    except ValueError as exc:
        print(f"dms-battery-threshold: {exc}", file=sys.stderr)
        return 1

    if not args.dry_run and os.geteuid() != 0:
        print("dms-battery-threshold: root required for real writes", file=sys.stderr)
        return 1

    targets = find_targets(sysfs_root)
    if not targets and not args.dry_run:
        deadline = time.monotonic() + RETRY_SECONDS
        while time.monotonic() < deadline:
            time.sleep(RETRY_INTERVAL)
            targets = find_targets(sysfs_root)
            if targets:
                break

    if not targets:
        print("dms-battery-threshold: no charge threshold sysfs attribute found", file=sys.stderr)
        return 2  # matches DMS noThresholdExitCode

    ok = False
    for attr in targets:
        try:
            current = int(attr.read_text(encoding="ascii").strip())
        except (OSError, ValueError):
            current = None

        if current == limit:
            print(f"dms-battery-threshold: {attr} already {limit}")
            ok = True
            continue

        if args.dry_run:
            print(f"dms-battery-threshold: would write {limit} to {attr} (current {current})")
            ok = True
            continue

        try:
            attr.write_text(f"{limit}\n", encoding="ascii")
        except OSError as exc:
            print(f"dms-battery-threshold: write {attr} failed: {exc}", file=sys.stderr)
            continue

        print(f"dms-battery-threshold: wrote {limit} to {attr}")
        ok = True

    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
