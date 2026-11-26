#!/usr/bin/env python3
"""Turns design/stickers/*.png into an asset catalog inside ThemeCanvasCore.

Usage: python3 tools/import_stickers.py
"""
import json
import pathlib
import shutil

root = pathlib.Path(__file__).resolve().parent.parent
src = root / "design" / "stickers"
catalog = root / "Packages/ThemeCanvasCore/Sources/ThemeCanvasCore/Resources/Stickers.xcassets"

if catalog.exists():
    shutil.rmtree(catalog)
catalog.mkdir(parents=True)
(catalog / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2))

count = 0
for png in sorted(src.glob("*.png")):
    name = "sticker_" + png.stem
    imageset = catalog / f"{name}.imageset"
    imageset.mkdir()
    shutil.copy(png, imageset / png.name)
    contents = {
        "images": [{"filename": png.name, "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }
    (imageset / "Contents.json").write_text(json.dumps(contents, indent=2))
    count += 1

print(f"Imported {count} stickers into {catalog.relative_to(root)}")
