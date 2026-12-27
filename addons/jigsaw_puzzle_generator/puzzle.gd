@icon("res://addons/jigsaw_puzzle_generator/icon.png")
class_name JigsawPuzzle
extends Node2D
## Cuts a texture into a playable jigsaw puzzle.
##
## Set [member puzzle] to any image and add the node to a scene. Pieces can be
## dragged with the mouse; neighbors that are dropped next to each other snap
## together and then move as a group. [signal puzzle_completed] fires when
## every piece is joined.

## Emitted when two groups snap together.
signal pieces_joined(piece: JigsawPiece, neighbor: JigsawPiece)
## Emitted once every piece is in a single group.
signal puzzle_completed

const _PIECE_SCENE := preload("res://addons/jigsaw_puzzle_generator/piece.tscn")
const _INSET := preload("res://addons/jigsaw_puzzle_generator/inset.png")
const _OUTSET := preload("res://addons/jigsaw_puzzle_generator/outset.png")
const _STRAIGHT := preload("res://addons/jigsaw_puzzle_generator/straight.png")

## The picture to cut up.
@export var puzzle: Texture2D
## How many pieces to cut. Pieces are square, so the grid is the closest fit
## to the picture's shape and the count can differ slightly (see
## [method get_piece_count]). Any strip left over at the right or bottom edge
## of the picture is trimmed.
@export_range(4, 2000) var number_of_pieces: int = 100
## Tab size as a fraction of the piece size. A 100 px piece with 0.13 gets
## 13 px of room for tabs on every side.
@export var piece_margin: float = 0.13
## If true, a dropped piece snaps when it overlaps a neighbor anywhere;
## if false, the matching edges have to line up.
@export var match_whole_piece := false
## Scatter the pieces when the puzzle starts.
@export var shuffle_on_ready := true
## Random seed for the tab layout; 0 picks a new layout every time.
@export var layout_seed: int = 0

var piece_size: int
var columns: int
var rows: int
var pieces: Array[JigsawPiece] = []

static var _mask_cache: Dictionary = {}  # "t_r_b_l" -> Texture2D, shared by all puzzles

var _dragged: JigsawPiece = null
var _completed := false


func _ready() -> void:
	if puzzle:
		build()


## (Re)builds the puzzle from [member puzzle]. Called automatically on ready.
func build() -> void:
	for p in pieces:
		p.queue_free()
	pieces.clear()
	_completed = false
	var rng := RandomNumberGenerator.new()
	if layout_seed != 0:
		rng.seed = layout_seed
	else:
		rng.randomize()

	var w := float(puzzle.get_width())
	var h := float(puzzle.get_height())
	columns = maxi(1, roundi(sqrt(number_of_pieces * w / h)))
	rows = maxi(1, roundi(float(number_of_pieces) / columns))
	piece_size = maxi(8, int(minf(w / columns, h / rows)))
	var margin := piece_size * piece_margin

	for y in rows:
		for x in columns:
			var piece: JigsawPiece = _PIECE_SCENE.instantiate()
			piece.sides = _generate_sides(x, y, rng)
			_add_neighbors(x, y, piece)
			piece.group = [piece]
			piece.texture = puzzle
			piece.region_rect = Rect2(x * piece_size - margin, y * piece_size - margin, piece_size + 2 * margin, piece_size + 2 * margin)
			piece.mask = get_mask(piece.sides)
			piece.position = Vector2(x, y) * piece_size
			pieces.append(piece)
			add_child(piece)
	if shuffle_on_ready:
		shuffle()


## Number of pieces actually cut.
func get_piece_count() -> int:
	return pieces.size()


## True once every piece has been joined.
func is_completed() -> bool:
	return _completed


## Scatters pieces randomly inside [param area] (in this node's coordinates).
## With no area, uses the visible screen.
func shuffle(area := Rect2()) -> void:
	if area.get_area() == 0:
		var screen := get_viewport_rect().size / get_canvas_transform().get_scale()
		area = Rect2(-get_canvas_transform().origin / get_canvas_transform().get_scale() - global_position, screen)
	for piece in pieces:
		piece.position = Vector2(
			randf_range(area.position.x + piece_size * 0.5, area.end.x - piece_size * 0.5),
			randf_range(area.position.y + piece_size * 0.5, area.end.y - piece_size * 0.5))


## Mask texture for a piece with the given side styles, built once and cached.
static func get_mask(sides: Dictionary) -> Texture2D:
	var key := "%d_%d_%d_%d" % [sides[JigsawPiece.SIDE.TOP], sides[JigsawPiece.SIDE.RIGHT], sides[JigsawPiece.SIDE.BOTTOM], sides[JigsawPiece.SIDE.LEFT]]
	if not _mask_cache.has(key):
		_mask_cache[key] = _build_mask(sides)
	return _mask_cache[key]


static func _build_mask(sides: Dictionary) -> Texture2D:
	var mask := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	mask.fill(Color.BLACK)
	# Edge shapes are drawn for the top side; rotate them for the others.
	var turns := {JigsawPiece.SIDE.TOP: 0, JigsawPiece.SIDE.RIGHT: 1, JigsawPiece.SIDE.BOTTOM: 2, JigsawPiece.SIDE.LEFT: 3}
	for side in turns:
		var src: Texture2D = _STRAIGHT
		match sides[side]:
			JigsawPiece.STYLE.INSET: src = _INSET
			JigsawPiece.STYLE.OUTSET: src = _OUTSET
		var img := src.get_image()
		img.convert(Image.FORMAT_RGBA8)
		match turns[side]:
			1: img.rotate_90(CLOCKWISE)
			2: img.rotate_180()
			3: img.rotate_90(COUNTERCLOCKWISE)
		mask.blend_rect(img, Rect2i(0, 0, 256, 256), Vector2i.ZERO)
	return ImageTexture.create_from_image(mask)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragged = _piece_under_mouse()
			if _dragged:
				var mouse := get_global_mouse_position()
				for p in _dragged.group:
					p.offset_value = p.global_position - mouse
					move_child(p, -1)  # Bring the group to the front.
				get_viewport().set_input_as_handled()
		elif _dragged:
			_drop(_dragged)
			_dragged = null
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragged:
		var mouse := get_global_mouse_position()
		for p in _dragged.group:
			p.global_position = mouse + p.offset_value


func _piece_under_mouse() -> JigsawPiece:
	# Children later in the list are drawn on top, so search from the end.
	for i in range(get_child_count() - 1, -1, -1):
		var p := get_child(i) as JigsawPiece
		if p and p.mouse_inside:
			return p
	return null


func _drop(piece: JigsawPiece) -> void:
	for p in piece.group:
		var neighbor := p.next_to_neighbor(match_whole_piece)
		if neighbor and neighbor.group != p.group:
			_join(p, neighbor)
			return


func _join(piece: JigsawPiece, neighbor: JigsawPiece) -> void:
	var target := neighbor.position
	match neighbor:
		piece.left_neighbor: target += Vector2(piece_size, 0)
		piece.right_neighbor: target -= Vector2(piece_size, 0)
		piece.top_neighbor: target += Vector2(0, piece_size)
		piece.bottom_neighbor: target -= Vector2(0, piece_size)
	var adjust := target - piece.position
	for p in piece.group:
		p.position += adjust
	var merged := piece.group
	for p in neighbor.group:
		merged.append(p)
		p.group = merged
	pieces_joined.emit(piece, neighbor)
	if merged.size() == pieces.size() and not _completed:
		_completed = true
		puzzle_completed.emit()


func _generate_sides(x: int, y: int, rng: RandomNumberGenerator) -> Dictionary:
	var S := JigsawPiece.SIDE
	var T := JigsawPiece.STYLE
	var rv := {}
	rv[S.RIGHT] = T.STRAIGHT if x == columns - 1 else (T.INSET if rng.randf() > 0.5 else T.OUTSET)
	rv[S.BOTTOM] = T.STRAIGHT if y == rows - 1 else (T.INSET if rng.randf() > 0.5 else T.OUTSET)
	rv[S.LEFT] = _opposite(pieces.back().sides[S.RIGHT]) if x > 0 else T.STRAIGHT
	rv[S.TOP] = _opposite(pieces[pieces.size() - columns].sides[S.BOTTOM]) if y > 0 else T.STRAIGHT
	return rv


func _opposite(style: int) -> int:
	return JigsawPiece.STYLE.OUTSET if style == JigsawPiece.STYLE.INSET else JigsawPiece.STYLE.INSET


func _add_neighbors(x: int, y: int, piece: JigsawPiece) -> void:
	if x > 0:
		var left: JigsawPiece = pieces.back()
		left.right_neighbor = piece
		piece.left_neighbor = left
	if y > 0:
		var top: JigsawPiece = pieces[pieces.size() - columns]
		top.bottom_neighbor = piece
		piece.top_neighbor = top
