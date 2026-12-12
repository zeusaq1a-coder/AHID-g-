# Meshy / image-AI prompts (anime style)

## Step 1: concept image (any image AI)
Use this frame for each character:
"Full-body character turnaround, front view, A-pose, arms slightly away from body, neutral expression, plain light-grey background, no shadow, anime game style (cel-shaded, clean line art, high detail costume), [CHARACTER]."

## Characters
**Kaelos, The Crownless (player):** young prince in his twenties, wild ash-grey hair, ember-orange eyes, scarred torso, tattered black royal cloak with rusted chain-crown fragments on his brow, dark armour pieces with glowing orange cracks, bare forearms wrapped in chains, carries a broken-edge sword (Penthos).

**Nyxara, the Hollow Queen:** tall elegant woman, long black hair floating like smoke, pale skin, hollow glowing white eyes, flowing black and violet gown that dissolves into shadow at the hem, crown of black thorns, ethereal and dangerous.

**Elyra (Nyxara's disguise):** gentle young woman in a simple forest-green dress, silver hair, kind face, small leaf pendant (use as the "innocent" version of Nyxara).

**Niobe, the Weeping Titan (boss 1):** colossal stone-skinned woman in tattered veil, tears of glowing pale-blue crystal falling from her eyes, cracked marble body with blue light inside, long ruined robes, sorrowful and monumental.

**Ash wretch (enemy):** hunched humanoid made of ash and charred bone, hollow cracked mask face, glowing red eyes, long thin arms, tattered grey rags.

**Pyrathos, the Ash King (final villain, later):** towering armoured king of burnt black metal, molten orange cracks, crown of fire, flowing ash cape.

## Step 2: Meshy
1. Image to 3D with your concept image (A-pose, one character, plain background).
2. Pick the cleanest result, then Auto-Rig.
3. Add animations: idle, run, jump, attack, roll (name them with those words).
4. Export GLB and save as `models/kaelos.glb`, `models/wretch.glb`, `models/niobe.glb`.
5. Play in Godot: the game scales the model, aligns the feet, adds ink outlines and toon shading.

## Tips
- Keep clothes simple at first; complex capes/hair rig badly.
- Generate each character several times and pick the best.
- Boss (Niobe) can be a static or simply animated model first.
