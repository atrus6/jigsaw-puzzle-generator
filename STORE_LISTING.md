# Store listing: Jigsaw Puzzle Generator

Draft for the Godot Asset Store (store.godotengine.org). Copy each field into
the asset's Settings, Media and Versions tabs.

## Settings

**Asset name:** Jigsaw Puzzle Generator

**Publisher:** Bearsif Industries

**Summary:** Cuts any image into a playable jigsaw puzzle with draggable pieces that snap together.

**Description:**

Turns any image into a playable jigsaw puzzle. Pieces get real tabs and
blanks, can be dragged with the mouse, and snap together when you drop a
piece next to its neighbor. Joined pieces move as a group, and you get a
signal when the picture is complete.

- Any `Texture2D` as the picture, any number of pieces.
- Random or seeded tab layouts.
- Drag-and-drop with the touched group brought to the front.
- Snapping by matching edges, or by any overlap for younger players.
- `pieces_joined` and `puzzle_completed` signals.
- Piece masks are built once in memory and shared between puzzles, so nothing
  is written to disk and it works in exported games.

Install by copying `addons/jigsaw_puzzle_generator` into your project's `addons` folder. Full documentation, a demo project and tests are in the source repository.

**Dependencies:** None.

**Asset type:** Addon

**Category:** 2D Tools (pick the closest available)

**Tags:** puzzle, 2d, procedural, casual

**License:** MIT

**Source code link:** (the repository URL once it's published)

**AI usage disclosure:** Yes. Parts of this addon's code and documentation were written with AI assistance and then reviewed and tested. (The store makes this field mandatory when AI was used; adjust the wording if you prefer.)

## Media

**Thumbnail (16:9):** `media/thumbnail.png`

**Screenshots:** `media/screenshot_demo.png`

## Version 1.0.0

**Files:** the ZIP from `git archive` (see `RELEASING.md` in the parent folder); it contains only `addons/jigsaw_puzzle_generator`.

**Minimum Godot version:** 4.7 (developed and tested on 4.7.2)

**Changelog:** see `CHANGELOG.md`.
