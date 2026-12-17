# Rift Haven 3D (Godot 4)

The 3D version of Rift Haven, built with the free [Godot 4](https://godotengine.org)
engine (MIT license: no fees or royalties, even if you sell the game).
The old pygame version is still in the git history if you ever need it.

## How to play

Double-click **`Play Game.bat`** to start the game, or **`Open in Godot Editor.bat`**
to open the project in Godot (then press **F5** to play). Both expect Godot 4.8
in `Downloads\Godot_v4.8-stable_win64.exe\`. If you move Godot, edit the path in the two `.bat` files.

Controls: **WASD / arrows** move, **Shift** run, **E / Space** interact or
continue dialogue, **mouse wheel** zoom, **Esc** quit.

## The world so far

- **Home** (start): you wake up in your house. It has the fireplace, the
  trophy cabinet, your stash, the bed (sleep), the kitchen and the dinner table.
  Elder Maren and Chef Bruno are here.
- **Haven Outside**: your log cabin in a forest clearing with the four rift
  portals (Magma Cave, Frost Hollow, Mossy Ruins, Void Rift), glowshrooms,
  rift eggs, Scout Lira, and Smith Torvald at his upgrade station. The path at
  the top left leads to town.
- **Rift Haven Town**: potion shop, weapon shop, town hall, the square with
  its fountain, and the garden. The road at the bottom leads home.

Shop interiors, rift areas and combat are not built yet; their doors say so.

## Project layout

```
rift-haven-3d/
├── project.godot            # Godot project settings
├── Play Game.bat            # double-click to play
├── scenes/main.tscn         # entry scene (just runs scripts/main.gd)
├── scripts/
│   ├── main.gd              # areas list, travel/fades, lighting, dialogue
│   ├── areas/
│   │   ├── area.gd          # shared base: ground, houses, trees, portals...
│   │   ├── home.gd          # house interior (start)
│   │   ├── outside.gd       # hub with the portals
│   │   └── town.gd          # the town
│   ├── hero_model.gd        # stand-in character model + walk animation
│   ├── player.gd            # movement and collision
│   ├── camera_rig.gd        # follow camera + zoom
│   ├── npc.gd               # townsfolk that face the player
│   ├── ui.gd                # area name, prompts, dialogue box, fades
│   └── kit.gd               # helpers for building props from basic shapes
├── shaders/                 # ground, brick/wood/roof, portal swirl
├── data/                    # game data (JSON) from the original game
└── reference_art/           # the original 2D art, kept as reference
```

To add a new place: make `scripts/areas/<name>.gd` extending `area.gd`, add it
to `AREAS` in `main.gd`, and point a door at it with `{"to": "<name>", "spawn": "..."}`.

## Replacing the stand-in hero with a real 3D model

1. Make a 3D model from the character sheet with an image-to-3D tool
   (for example Meshy or Tripo; both have free tiers). Check the tool's
   license allows commercial use if you plan to sell the game.
2. Upload it to [Mixamo](https://www.mixamo.com) (free) to rig it and add
   *Idle*, *Walk* and *Run* animations, then export it as FBX or convert it to `.glb`.
3. Put the file in `rift-haven-3d/models/` and tell Claude. Swapping it in only
   touches `player.gd`. The player calls `animate(delta, amount)` on the model
   every frame, so the new model just needs that same method.

## Screenshots without opening the editor

```
Godot_v4.8-stable_win64.exe --path rift-haven-3d -- --screenshot
```

This saves a few views to `rift-haven-3d/screenshots/` and quits.
