extends SceneTree
## Builds a small puzzle and solves it programmatically. Run:
##   godot4 --headless --path . --script res://tests/test_puzzle.gd

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("   ok   " if cond else "  FAIL  ") + label)
	if not cond:
		failures += 1


func _initialize() -> void:
	var puzzle := JigsawPuzzle.new()
	puzzle.puzzle = load("res://demo/picture.png")
	puzzle.number_of_pieces = 12
	puzzle.shuffle_on_ready = false
	puzzle.layout_seed = 42
	var completed := [false]
	puzzle.puzzle_completed.connect(func(): completed[0] = true)
	root.add_child.call_deferred(puzzle)
	await process_frame

	var n := puzzle.get_piece_count()
	check(n == 12, "cut %d pieces (%dx%d)" % [n, puzzle.columns, puzzle.rows])
	var p0 := puzzle.pieces[0]
	check(p0.sides[JigsawPiece.SIDE.TOP] == JigsawPiece.STYLE.STRAIGHT and p0.sides[JigsawPiece.SIDE.LEFT] == JigsawPiece.STYLE.STRAIGHT, "corner piece has straight edges")
	var p1 := puzzle.pieces[1]
	check(p0.sides[JigsawPiece.SIDE.RIGHT] != p1.sides[JigsawPiece.SIDE.LEFT], "neighboring edges interlock")
	check(JigsawPuzzle.get_mask(p0.sides) == JigsawPuzzle.get_mask(p0.sides), "masks are cached")

	# Nudge piece 1 off by a few pixels: dropping it should snap it back flush.
	p1.position += Vector2(6, -5)
	for i in 3:
		await physics_frame
	puzzle._drop(p1)
	check(p1.position.is_equal_approx(p0.position + Vector2(puzzle.piece_size, 0)), "dropped piece snaps flush to its neighbor")
	check(p1.group == p0.group and p0.group.size() == 2, "the two pieces now share a group")

	# Drop every piece in its solved place; the puzzle should complete.
	for p in puzzle.pieces:
		puzzle._drop(p)
	check(completed[0] and puzzle.is_completed(), "puzzle_completed emitted")
	check(p0.group.size() == n, "all pieces in one group")

	puzzle.queue_free()
	print("ALL CHECKS PASSED" if failures == 0 else "%d CHECK(S) FAILED" % failures)
	quit(1 if failures else 0)
