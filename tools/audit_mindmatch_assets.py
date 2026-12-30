#!/usr/bin/env python3
from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[1]
missing = []

pubspec = (ROOT / "pubspec.yaml").read_text(encoding="utf-8")
asset_dirs = re.findall(r"^\s+- (assets/[^\s]+)", pubspec, flags=re.MULTILINE)
for directory in asset_dirs:
    if not (ROOT / directory).is_dir():
        missing.append(f"Asset directory declared in pubspec.yaml is missing: {directory}")

static_assets = set()
for dart_file in (ROOT / "lib").rglob("*.dart"):
    source = dart_file.read_text(encoding="utf-8")
    static_assets.update(re.findall(r"assets/[A-Za-z0-9_.\-/]+", source))

for asset in sorted(static_assets):
    if asset.endswith("_") or asset.endswith("/"):
        continue
    if not (ROOT / asset).is_file():
        missing.append(f"Referenced asset is missing: {asset}")

for story_index in range(1, 16):
    folder = ROOT / "assets" / "images" / "stories" / f"story_{story_index:02d}"
    if not folder.is_dir():
        missing.append(f"Story asset folder is missing: {folder.relative_to(ROOT)}")
        continue

    cover = folder / "cover.webp"
    if not cover.is_file():
        missing.append(f"Story cover is missing: {cover.relative_to(ROOT)}")

    for scene_index in range(1, 22):
        padded = folder / f"scene_{scene_index:02d}.webp"
        unpadded = folder / f"scene_{scene_index}.webp"
        if not padded.is_file() and not unpadded.is_file():
            missing.append(
                f"Story scene asset is missing: "
                f"{folder.relative_to(ROOT)}/scene_{scene_index:02d}.webp"
            )

if missing:
    print("MINDMATCH asset audit failed:")
    for item in missing:
        print(f"- {item}")
    sys.exit(1)

print(f"MINDMATCH asset audit passed: {len(static_assets)} static asset references checked; 15 story folders checked.")
