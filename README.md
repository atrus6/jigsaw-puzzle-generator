# Jigsaw Puzzle Generator

Turns any image into a playable jigsaw puzzle. Pieces get real tabs and
blanks, can be dragged with the mouse, and snap together when you drop a
piece next to its neighbor. Joined pieces move as a group, and you get a
signal when the picture is complete.

![Screenshot](media/screenshot_demo.png)

- Any `Texture2D` as the picture, any number of pieces.
- Random or seeded tab layouts.
- Drag-and-drop with the touched group brought to the front.
- Snapping by matching edges, or by any overlap for younger players.
- `pieces_joined` and `puzzle_completed` signals.
- Piece masks are built once in memory and shared between puzzles, so nothing
  is written to disk and it works in exported games.

## Install

Copy `addons/jigsaw_puzzle_generator` into your project's `addons` folder,
add a **JigsawPuzzle** node (a `Node2D`) and set its `puzzle` texture.

## Quick start

```gdscript
@onready var puzzle: JigsawPuzzle = $JigsawPuzzle

func _ready() -> void:
	puzzle.number_of_pieces = 48
	puzzle.puzzle_completed.connect(func(): $WinLabel.show())
	puzzle.build()                 # (also runs automatically on ready)
```

## Properties

| Property | Default | |
|---|---|---|
| `puzzle` | | The picture. |
| `number_of_pieces` | 100 | Target count; pieces are square, so the grid is the closest fit to the picture's shape (see `get_piece_count()`). |
| `piece_margin` | 0.13 | Tab size, as a fraction of the piece size. |
| `match_whole_piece` | `false` | Snap on any overlap instead of matching edges. |
| `shuffle_on_ready` | `true` | Scatter the pieces when the puzzle starts. |
| `layout_seed` | 0 | Same seed, same tab layout. 0 is random. |

Methods: `build()`, `shuffle(area)`, `get_piece_count()`, `is_completed()`.

## Changes from earlier versions

- The classes are now `JigsawPuzzle` and `JigsawPiece` (they were `Puzzle` and
  `Piece`) so they don't clash with your own classes.
- Masks are no longer cached as PNG files inside the addon folder, which failed
  in exported games; startup is also much faster.
- Dragging picks the top-most piece, and the piece count is closer to the
  number you ask for.

## Demo

Open the project and press Play, then drag pieces together.

## Tests

```bash
godot4 --headless --path . --script res://tests/test_puzzle.gd
```

## License

MIT, see [LICENSE](LICENSE). Made by Bearsif Industries.
