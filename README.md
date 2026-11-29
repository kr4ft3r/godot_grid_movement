# Godot Grid Movement Addon

Easy grid-based movement that can use multiple Godot's tilemap layers as grid. Used when you do not wish physics but rather a neat step-by-step movement of bodies inside a grid of squares and with facing direction, and would prefer a solution that works natively with Godot's tilemaps.

While main use is for retro JRPG-like movement, you can probably use it for any other use case, as long as you need a grid-based movement. Whether this will be real time or turn-based movement depends on your implementation, the addon does not worry about that. However, the addon is not optimized to handle thousands of bodies in real time.

![Example](./docs/example.gif)

Animation stutters in the animated image above are due to GIF issue and are not in the runtime.

This addon handles:
- Movements and (optionally) animations of bodies inside a grid.
- Walkable and blocked cells.
- Body facing direction (for interaction with the world and other bodies).

Features:
- Any amount of overlapping tilemap layers
- Custom data layer of a tilemap decides walkable cells
- Signals for implementing your own functionalities and animations
- Collision layers (TODO)
- Tilemaps with tiles of varying size, by the power of base cell size (TODO).

## Installation

Clone the files anywhere in your project. To follow the standards I recommend a new folder inside "addons" folder, example: `res://addons/grid-movement`

### Download option: zip

If you are not a Git user you may download zip from this page.

1. On Github project page click the "Code" button which is just above and right
2. In the menu that opens find the "Download ZIP" option
3. Unpack the downloaded zip somewhere suitable (recommended `res://addons/grid-movement`)

## Usage

#### Assets

Decide the cell (tile) size and import appropriate tileset. In the tileset assign a new custom data layer called "walkable" (or use different name when configuring GridMovement object) of type bool and paint this property on walkable tiles. All other tiles in tileset and missing tiles in tilemap will be unwalkabe.

#### Scene

Create a node with script GridMovement and also add at least one TileMapLayer to the same scene. Configure GridMovement params with your cell size and other options and add your TileMapLayer(s) to the `tilemaps` array. Only add tilemap layers that deal with walkability of tiles, there is no need to add any cosmetic or other types of layers. Remember that **empty tiles in tilemap will be unwalkable** so only add layers that take care of walkability.

There is no specific hierarchy requirement, your nodes can be arranged in any way. Also, any hierarchy requirements that may exist for tilemaps are likely not needed as we will not be using physics and the body's global position will be handled by addons, but use common sense.

#### Code

Spawn your characters or whatever and for each instantiate a GridBody object and add them to the grid with `MovementGrid::add_body()`. It is important to remember that GridBody's position is cell coordinates and not position in Godot's space. The position of body's representaion (node) will most likely be `(body.position * grid.cell_size) + (grid.cell_size * 0.5)` (additional half of cell size because body's position is at the center of tile).

All you have to do then is call the `MovementGrid::update()` wherever you see fit, depending on how your game manages its loop. Of course you will also need some logic for catching player input, managing bodies, moving bodies with `MovementGrid::set_direction()`, and managing all other gameplay and cosmetical elements.

#### TODO examples


