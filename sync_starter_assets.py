"""Export authentic lossless Cryptbound Godot 4 SpriteFrames (.tres) and scenes (.tscn) from starter-seed."""
from __future__ import annotations

import json
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

import spriteforge as sf
from sheet_export import describe as describe_sheet, godot_resources

DB_PATH = ROOT / "data" / "starter-seed" / "spriteforge.sqlite3"
ASSETS_DIR = Path(__file__).resolve().parent / "assets"
ASSETS_DIR.mkdir(parents=True, exist_ok=True)

WANTED = {
    "knight_walk": ("Crypt Knight Walk", "walk", True),
    "knight_jump": ("Crypt Knight Jump", "jump", False),
    "knight_attack": ("Crypt Knight Attack", "attack", False),
    "skeleton": ("Skeleton Archer Volley", "volley", True),
    "wraith": ("Crypt Shadow Wraith", "float", True),
    "torch": ("Dungeon Torch Brazier", "burn", True),
    "chest": ("Ironbound Mimic Chest", "chatter", True),
    "potion": ("Ruby Health Potion", "idle", True),
    "sparks": ("Combat Impact Sparks", "burst", True),
}

conn = sqlite3.connect(str(DB_PATH))
rows = conn.execute("SELECT id, metadata FROM assets").fetchall()
conn.close()

by_title = {}
for aid, raw in rows:
    meta = json.loads(raw)
    by_title[meta.get("title")] = (aid, meta)

manifest = {}
knight_ext_lines = []
knight_sub_lines = []
knight_anim_entries = []

for slug, (title, tag, loop_flag) in WANTED.items():
    if title not in by_title:
        raise RuntimeError(f"Missing starter asset: {title}")
    aid, meta = by_title[title]
    sheet, info = describe_sheet(meta)
    info["tag"] = tag
    info["loop"] = loop_flag
    png_bytes = sf.encode_png(sheet, meta["palette"], "transparent")

    out_sub = ASSETS_DIR / slug
    out_sub.mkdir(parents=True, exist_ok=True)
    (out_sub / "sprite.png").write_bytes(png_bytes)
    tres_text, tscn_text = godot_resources(info)
    (out_sub / "animation.tres").write_text(tres_text, encoding="utf-8")
    (out_sub / "sprite.tscn").write_text(tscn_text, encoding="utf-8")

    manifest[slug] = {
        "id": aid,
        "title": title,
        "tag": tag,
        "width": meta["width"],
        "height": meta["height"],
        "frames": meta["frames"],
        "fps": round(info["fps"], 2),
        "colors": len(meta["palette"]) - 1,
    }

    if slug.startswith("knight_"):
        knight_ext_lines.append(f'[ext_resource type="Texture2D" path="res://assets/{slug}/sprite.png" id="{slug}_sheet"]')
        frame_refs = []
        for f in info["frames"]:
            i = f["index"]
            x, y, w, h = f["trim"]
            fid = f"{slug}_{i}"
            knight_sub_lines.extend([
                f'[sub_resource type="AtlasTexture" id="{fid}"]',
                f'atlas = ExtResource("{slug}_sheet")',
                f'region = Rect2({f["x"]}, {f["y"]}, {w}, {h})',
                f'margin = Rect2({x}, {y}, {f["source_width"] - w}, {f["source_height"] - h})',
                "filter_clip = true",
                "",
            ])
            frame_refs.append(f'{{"duration": 1.0, "texture": SubResource("{fid}")}}')
        speed = round(1000.0 / info["frame_duration_ms"], 2)
        knight_anim_entries.append(
            f'{{"frames": [{", ".join(frame_refs)}], "loop": {str(loop_flag).lower()}, "name": &"{tag}", "speed": {speed}}}'
        )

knight_dir = ASSETS_DIR / "knight"
knight_dir.mkdir(parents=True, exist_ok=True)
combined_tres = "\n".join(
    ['[gd_resource type="SpriteFrames" format=3]', ""]
    + knight_ext_lines
    + [""]
    + knight_sub_lines
    + ["[resource]", "animations = [" + ", ".join(knight_anim_entries) + "]"]
) + "\n"
(knight_dir / "knight_frames.tres").write_text(combined_tres, encoding="utf-8")
(ASSETS_DIR / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print(f"EXPORTED_GODOT_CRYPTBOUND_ASSETS count={len(manifest)}")
