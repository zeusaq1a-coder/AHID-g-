# ASHES OF THE CROWN - Master Plan

**One line:** A cinematic, realistic dark-fantasy open-world action-adventure. A prince frees an ancient evil, dies, returns from the abyss, and decides what kind of legend he becomes.

## Reference feel (inspiration only, never copy)
- Freedom and scale: GTA (a world full of things to do, a mount/vehicle, reactive streets).
- Traversal: Prince of Persia (wall-run, ledges, acrobatic flow).
- Combat: God of War (weighty hits, lock-on, finishers, boss spectacle).
- Look: CINEMATIC REALISTIC (decision: not anime). Moody dusk light, fog, bloom, film grade, cinematic camera work. An anime/toon look is still available: set `ANIME := true` in `scripts/style.gd`.

## Anime style guide
- Cel/toon shading + ink outline on every character (done in `scripts/visual.gd`).
- Dusk palette: violet sky, orange horizon, saturated colour grade, bloom on magic and fire.
- Cinematic language: letterbox bars, fly-over intros, boss reveals, slow-motion finishers, hit-stop, screen shake.
- Characters: stylised anime proportions, strong silhouettes, one glowing accent colour per character.

## The world (one region per power; build one at a time)
Hub + 7 regions. Each region = a biome, a settlement, a boss, side activities, a power.
1. Aetheron Ruins (start hub) - Niobe, the Weeping Titan - Tide of Sorrows
2. Sun Forge - Hepharos the Unbroken - Emperor's Wrath (fire)
3. Hollow Library - Mnemosor - Fate's Eye (slow time)
4. Bone Kingdom - Thanokar - Throne of Death
5. Garden of Dawn - Helara, the Last Angel - Light That Burns
6. Void Between - Argos - Unseen Hand
7. Throne of Gods - The Pantheon - Omnicide

## What the player does (the "vast things to do")
- Main story (7 bosses) and Memory Fragments (playable flashbacks).
- Roaming: mount (horse / chariot), fast travel shrines, climbable towers that reveal the map.
- Side activities: bounty hunts, ruin dungeons, parkour trials, arena fights, hidden shrines, collectibles, races.
- Settlement states that change with your Corruption (people welcome or flee you).
- Three endings: Domination, Annihilation, The Crownless.

## Tech plan (Godot 4, PC first)
- Now: 3D slice with parkour, lock-on combat, boss, cinematic intro (this project).
- World scale: Terrain3D addon, regions as separate scenes streamed in/out, LOD + occlusion.
- Characters: Meshy -> GLB (auto-rig + animations) -> `models/` (auto-loaded, toon + outline applied).
- Later: dialogue + quest system, save/load, mount, NPC crowds, audio (music + voice), controller UI.

## AI-assisted production pipeline
- Concept art: image AI -> approved turnaround per character.
- 3D: Meshy image-to-3D, auto-rig, animation library, retopo/clean-up in Blender when needed.
- Animation: Meshy/Mixamo base, hand-tune key combat moves.
- Code: coding agent with the gamedev skills in this repo (`CLAUDE.md`).
- Audio: AI music and SFX for prototype, replace with composed/recorded audio for release.
- Always keep human taste as the filter: AI makes drafts, you pick and polish.

## Milestones
1. [x] Greybox 3D slice (parkour, combat, boss)
2. [x] Anime look + cinematic intro (this build)
3. [ ] Meshy characters in game (Kaelos, wretch, Niobe) with real animations
4. [ ] Combat polish pass: hit reactions, parry, finishers, boss phases
5. [ ] Open terrain for Region 1 (Terrain3D) + mount + fast travel
6. [ ] Story: prologue cutscenes (Forbidden Woods, the beheading, rebirth)
7. [ ] Public demo (15-20 min) + trailer + wishlist page
8. [ ] Regions 2-7, one at a time
9. [ ] Final battle, three endings, release

## Rules
- Original names, characters, maps and assets only. All names are working names until trademark/domain checks.
- Ship small, polished slices. A world is built one region at a time.
