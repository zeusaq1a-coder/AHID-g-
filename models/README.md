# Models (drop Meshy GLB files here)

The game auto-loads these files if they exist, scales them to the right height, stands them on the ground
and plays animations whose names contain: idle, run (or walk), jump, attack, roll. Without a file it uses a glowing placeholder capsule.

| File | Character | Height |
|---|---|---|
| `kaelos.glb` | Kaelos, The Crownless (player) | 1.85 m |
| `wretch.glb` | Ash wretch (enemy) | 1.8 m |
| `niobe.glb` | Niobe, the Weeping Titan (boss) | 5.5 m |

## Meshy pipeline
1. Make a clean concept image: one character, full body, A-pose, front view, plain background.
2. Meshy -> Image to 3D -> pick the best result.
3. Meshy -> Auto-Rig, then add animations (idle, run, jump, attack, roll) from Meshy or Mixamo.
4. Export **GLB** with animations and put it in this folder with the name above.
5. Models should face +Z (the glTF default). Open Godot once so it imports the files, then press Play.
