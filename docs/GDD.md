# Ashes of the Crown - Game Design (working)

**Pitch:** The hero was the villain all along. A prince frees an ancient evil, is beheaded, and returns from hell as something darker to burn the world. Dark mythological action for mobile.
Full narrative: `docs/STORY.md`.

## Decisions
- Engine: Godot 4 (GDScript), mobile renderer, landscape.
- Perspective: 3D third-person action-adventure (God of War combat + Prince of Persia parkour), PC first.
- Style: anime cel-shading with ink outlines and cinematic camera (see docs/MASTER_PLAN.md).
- Characters: anime style, generated with Meshy (image-to-3D, auto-rig) -> GLB -> Godot (`models/`).
- Target: PC (Forward+ renderer). Phone port later.
- Art direction: black silhouettes + glowing ember/ice HDR accents (bloom). Drawn in code for now; real art to follow in the same style.

## Controls (PC)
- WASD move, mouse look, LMB light combo (3 hits), RMB heavy, Space jump / double jump, hold Space on a wall = wall-run, Space on wall = wall-jump, Shift dodge, Q lock-on, E Oblivion. Gamepad supported.

## Systems
- **Penthos** - main weapon, upgrades with each Shard.
- **Ash Meter** - fills by dealing and taking damage. Full = Oblivion Mode.
- **Oblivion Mode** - 5 s, enemies slowed, damage x3.
- **Corruption Track** - kills change Kaelos's look (horns at 3, extra arms at 6, extra eyes at 9). NPCs flee at high corruption (not built yet).
- **Progression** - no levels; each boss gives a permanent power + Memory Fragment.

## Roadmap
1. [x] 3D greybox slice: ruins of Aetheron, parkour (wall-run, double jump), lock-on combat, Ash Meter, Oblivion, Niobe boss
1b. [ ] Replace capsules with Meshy characters; real animations
2. [ ] Playtest on a real phone; tune feel (hit-stop, screen shake, swipe thresholds)
3. [ ] Prologue / Act I cutscenes (Forbidden Woods, Elyra, the beheading)
4. [ ] Realm 2: Sun Forge - Hepharos (Emperor's Wrath: fire)
5. [ ] Realms 3-7, one per power (Fate's Eye, Throne of Death, Light That Burns, Unseen Hand, Omnicide)
6. [ ] Final battle (3 phases) + 3 endings (Domination / Annihilation / The Crownless)
7. [ ] Real art, audio, save system, export to Android
8. [ ] New Game+ and post-credits scene

## Seven realms (power gained)
1. Iron Gardens - Niobe - Tide of Sorrows (water/ice)
2. Sun Forge - Hepharos the Unbroken - Emperor's Wrath (fire)
3. Hollow Library - Mnemosor - Fate's Eye (slow time)
4. Bone Kingdom - Thanokar - Throne of Death (raise allies)
5. Garden of Dawn - Helara, the Last Angel - Light That Burns
6. Void Between - Argos - Unseen Hand (teleport, gravity)
7. Throne of Gods - The Pantheon - Omnicide
