# Ashes of the Crown - agent notes

Godot 4 (GDScript) 3D third-person action-adventure, PC first. Read `docs/GDD.md` first, `docs/STORY.md` for lore.

- Code lives in `scripts/`; the only scene is `main.tscn` and everything else is built in code.
- Keep placeholder art in code (`_draw`) until real assets exist.
-  PC first; keep 60 fps, avoid per-frame allocations. Characters load from `models/*.glb` via `scripts/visual.gd`.
- Useful skills (from awesome-gamedev-agent-skills): godot-gdscript, godot-2d-movement, godot-animation,
  godot-ui-control, godot-audio, godot-export, game-feel, level-design, save-systems, camera-systems.
- Verify with: `godot --headless --path . --import` then run the project.

Read `docs/MASTER_PLAN.md` for the long-term vision and `docs/MESHY_PROMPTS.md` for character prompts.

Daily workflow: read `TASKS.md`, do the first unchecked task only, commit, update the Log. Plugins: `docs/PLUGINS.md`. Automation: `docs/AUTOMATION.md`.
