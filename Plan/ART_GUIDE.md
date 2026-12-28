# The Castle School: art guide

Chapter 1 is the example. Every other chapter follows these rules.

## Size

- One Blender metre is one Godot metre. Aran is 1.6 metres tall. A desk is 5.6 metres high.
- The solid block decides how the room plays. The look sits on it and never changes it.

## Colours

| Use | Colour |
|---|---|
| Darkness and far things | Black and dark blue. Fog begins 13 metres from the camera |
| Stone | Blue-grey, `GreyBox.WALL` and `GreyBox.FLOOR` |
| Wood | Dark brown, `SchoolThings.OLD_WOOD` and `DARK_WOOD` |
| Something important | Small warm yellow light, `Style.WARM`. Nothing else is yellow and bright |
| Moon | Cold light blue |
| Danger | Red, only for eyes and Aran's scarf |
| Real life, the ending | Bright, normal colours. No fog, dust or dark corners |

## Light

1. The corners of the picture are always black (`shaders/dark_corners.gdshader`).
2. One or two lamps in each room (`Chapter.add_lamp`), and the torch.
3. Dust is seen only where light falls (`RoomAir`).
4. Aran has a weak light of his own, and hole edges have a line. Both are visible in full darkness.
5. The torch is weak: three steps.

## Surfaces

- Three shared surfaces in `props/surfaces`: stone, wood and paint. They are grey, and the game gives the colour.
- They are made by `art_source/make_surfaces.py`, with no outside pictures.
- `GreyBox.mesh` and `GreyBox.solid` choose the surface from the colour and size. Every edge is a little round.

## Shared school objects

`scripts/systems/scenery.gd` makes the background of each chapter. `scripts/parts/small_things.gd` has the things he carries.
`scripts/parts/school_things.gd`: desk, chair back, book, blackboard, window, castle door, bag, cupboard and
black shapes near the camera. Use these first. Add a new one there, not inside a chapter.

## Limits for one room

| What | Limit |
|---|---|
| Triangles in the picture | 150,000 |
| Lamps in the picture | 6, and 1 with shadows |
| A new surface picture | 512 x 512, or 1024 x 1024 for a face |
| Dust | 70 pieces |

These limits are a first guess. Phase 21 measures them on the test phone.

## Our own style

Straight, heavy, hand-made blocks with soft edges, school things of giant size, and one warm light. No yellow
raincoat, no lighter, no long-armed hats: nothing that belongs to Little Nightmares.
