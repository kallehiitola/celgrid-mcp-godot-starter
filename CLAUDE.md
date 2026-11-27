# Cryptbound Godot 4 Starter - Agent Instructions

This Godot 4 project uses **Celgrid MCP (`https://celgrid.ai/mcp` / `npx -y celgrid-mcp`)** for all pixel art sprites, tilesets, and animations.

## Art & Engine Rules
- Palette lock: `apollo` (Dungeon Apollo, 16 colors).
- Character and prop grid size: `24x24` pixels, `side` view, `dark` outline. VFX grid size: `16x16`.
- Always call `celgrid_guide` first in a fresh session.
- Generate base poses at `frames: 1, quality: "studio"`, then animate Walk, Jump, Attack, and Hurt with `source_asset` + `source_frame: 1`.
- Export via `celgrid_export` and drop the Godot folder (`sprite.png`, `animation.tres`, `sprite.tscn`) straight into `assets/<name>/`.
- Keep `texture_filter = 1` (Nearest) on every `CanvasItem` and integer viewport scaling in `project.godot`. Never drop blurry diffusion PNGs into `assets/`.
