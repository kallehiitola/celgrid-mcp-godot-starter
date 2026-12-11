# Celgrid MCP + Godot 4 Playable Starter (`celgrid-mcp-godot-starter`)

A minimal, zero-mixel **Godot 4.3+** dungeon platformer pre-loaded with authentic 24x24 **Cryptbound** sprites, native `SpriteFrames` (`.tres`), and `AnimatedSprite2D` scenes (`.tscn`) exported directly from [Celgrid](https://celgrid.ai).

## Play in 10 Seconds
1. Open **Godot 4.3+** and click **Import** -> select `project.godot`.
2. Press **F5** to launch `scenes/SkyHarborLevel.tscn`, a whole level made with Celgrid MCP (see below). The Cryptbound dungeon is in `scenes/CryptboundDungeon.tscn`: open it and press **F6**.
3. Controls: `A/D` or `Left/Right` to move, `W` or `Space` to jump, `J` or `Enter` to attack.

## Sky Harbor: a whole level made with Celgrid
`scenes/SkyHarborLevel.tscn` (180x320, record or play at 6x for 1080x1920) is an original level built entirely through Celgrid MCP: one `generation_mode: "scene"` concept, `scene_edit: "clear_background"` for the playable backdrop, `scene_edit: "isolate_props"` for the engineer and props, `celgrid_auto_slice` with `pad` to cut them out, `celgrid_generate` animations for the engineer (idle, walk, jump), lantern and pennant, and `celgrid_spin` for the windmill sails. Every sprite sheet and offset is Celgrid's own `celgrid_export` Godot pack (only the resource paths were made absolute, and the three engineer sheets share one `hero_frames.tres`); the lit beacon is the concept's own lamp pixels. The foot-baseline pivots put boots and bases flush on the decks. Open the scene and press F6: the engineer hops onto the spring pad, launches to the lighthouse terrace and lights the beacon. Set `auto_demo` off on the Hero node to play it yourself.

## Add New Matching Enemies or Bosses via Claude Code / Cursor
1. Connect Celgrid's hosted MCP server (zero local dependencies):
   ```bash
   claude mcp add celgrid --transport http https://celgrid.ai/mcp
   ```
   Or via npm stdio bridge:
   ```bash
   claude mcp add celgrid -e CELGRID_API_KEY=cg_live_your_key -- npx -y celgrid-mcp
   ```
2. Ask your coding agent:
   > "Using Celgrid MCP, generate a 24x24 side-view Cryptbound slime boss locked to the `apollo` palette with a 6-frame attack cycle, export its Godot 4 `animation.tres` and `sprite.tscn` into `assets/slime_boss/`, and instance it in `scenes/CryptboundDungeon.tscn`."

## Why Every Pixel Stays Razor Sharp
- Every sprite is an exact 24x24 (or 16x16 VFX) indexed integer matrix locked to the 16-color Dungeon Apollo palette with 0 semi-transparent alpha halo pixels.
- `project.godot` enables `default_texture_filter=0` (Nearest), integer viewport scaling (`320x180` -> `1280x720`), and 2D pixel snapping out of the box.
- Every exported `sprite.tscn` sets `texture_filter = 1` (Nearest) and bottom-center pivot offsets automatically.
- Includes `.mcp.json`, `CLAUDE.md`, and `.cursor/rules/celgrid-pixel-art.mdc` so AI coding agents preserve grid and palette rules automatically.

## Free Browser Pixel Editor
Edit any sprite in this repo for free (no signup, 0 credits, free Godot `.tres`/`.tscn` `.zip` exports) at https://celgrid.ai/studio.

## License
MIT (see `LICENSE`).
