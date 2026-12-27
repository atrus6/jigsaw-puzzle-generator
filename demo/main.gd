extends Node2D
## Jigsaw Puzzle demo: drag pieces together. Neighbors snap when dropped side
## by side; a message appears when the picture is complete.

@onready var puzzle: JigsawPuzzle = $JigsawPuzzle
@onready var status: Label = %Status


func _ready() -> void:
	puzzle.pieces_joined.connect(func(_a, _b): _update())
	puzzle.puzzle_completed.connect(func(): status.text = "Solved! Press Shuffle to play again.")
	%Shuffle.pressed.connect(func():
		puzzle.build()
		_update())
	_update()


func _update() -> void:
	if puzzle.is_completed():
		return
	var groups := {}
	for p in puzzle.pieces:
		groups[p.group] = true
	status.text = "%d pieces · %d groups left" % [puzzle.get_piece_count(), groups.size()]
