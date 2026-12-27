# Changelog

## 1.0.0 (2026-12-27)

First Asset Store release.

- Renamed `Puzzle` and `Piece` to `JigsawPuzzle` and `JigsawPiece`.
- Piece masks are built in memory instead of being written into the addon folder, which failed in exported games.
- Added `pieces_joined` and `puzzle_completed` signals, `layout_seed`, `shuffle_on_ready` and `build()`.
- Dragging picks the top-most piece; the piece count is closer to the requested number.
- Fixed the plugin registering a type with an invalid base class; removed debug prints.
- Fixed all GDScript warnings.
