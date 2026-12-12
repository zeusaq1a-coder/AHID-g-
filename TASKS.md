# TASKS - daily work queue (any session continues from here)

How to continue: read `CLAUDE.md`, `docs/MASTER_PLAN.md`, then do the first unchecked task below. Keep each day small (about one task). When done: tick it, commit, add notes under "Log".

## Strategy (best-of-best, in order)
1. Combat feels amazing first (hit, dodge, lock-on). Nothing else matters if this is weak.
2. One tiny, beautiful vertical slice (15-20 min) before any open world.
3. Cinematic quality: camera, light, sound, animation. Realistic dark-fantasy look.
4. Real characters (Meshy -> Mixamo -> `models/`), one at a time.
5. Then grow the world region by region. Never start region N+1 before region N is polished.

## Queue
- [ ] D1  Test current build in Godot; fix any errors shown by GitHub Action "Godot check".
- [ ] D2  Hero model: Meshy (no texture first) -> Mixamo rig -> `models/kaelos.glb`, check scale/facing.
- [ ] D3  Combat feel pass: hit reactions, enemy stagger, parry window, camera zoom on heavy hit.
- [ ] D4  Ash wretch model in game + 3 enemy variants (fast, heavy, ranged).
- [ ] D5  Mournara boss model + 3 phases + arena.
- [ ] D6  Install Phantom Camera; cinematic boss intro + finisher cutscene.
- [ ] D7  Terrain3D: first real outdoor area (replace flat greybox ground).
- [ ] D8  Dialogue + first cutscene (Forbidden Woods, Elyra meets the prince) with Dialogic.
- [ ] D9  Save/load + checkpoints + settings menu.
- [ ] D10 Audio pass: music, ambience, hit sounds, footsteps.
- [ ] D11 Mount (horse) + fast travel.
- [ ] D12 Side activity #1: bounty hunt. Quest log UI.
- [ ] D13 Performance pass (LOD, occlusion, shadows) and bug bash.
- [ ] D14 Record trailer footage; write store page text; public demo build.

## Log
- Project set up: Godot 4 3D slice, cinematic intro, Style switch (realistic default), concept boards, roster, plan.
