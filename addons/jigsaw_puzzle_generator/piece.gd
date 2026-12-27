class_name JigsawPiece
extends Sprite2D
## One piece of a [JigsawPuzzle]. Created by the puzzle; you don't normally
## instance it yourself.

enum STYLE {STRAIGHT, INSET, OUTSET}
enum SIDE {TOP, RIGHT, BOTTOM, LEFT}

var sides:Dictionary
var mask:Texture2D

# For dragging
var mouse_inside = false
var offset_value:Vector2

# For connecting
var group:Array[JigsawPiece]
var top_neighbor:JigsawPiece = null
var right_neighbor:JigsawPiece = null
var bottom_neighbor:JigsawPiece = null
var left_neighbor:JigsawPiece = null
	
func _ready() -> void:
	region_enabled = true
	material = material.duplicate(false)
	material.set("shader_parameter/mask_texture", mask)
	set_rect_uvs()
	$Area2D/all.shape.set_size(Vector2(region_rect.size.x, region_rect.size.y))
	$left/left.shape.set_size(Vector2(region_rect.size.x/4, region_rect.size.y))
	$right/right.shape.set_size(Vector2(region_rect.size.x/4, region_rect.size.y))
	$top/top.shape.set_size(Vector2(region_rect.size.x, region_rect.size.y/4))
	$bottom/bottom.shape.set_size(Vector2(region_rect.size.x, region_rect.size.y/4))
	$left/left.position = Vector2(-region_rect.size.x/4 + -region_rect.size.x/8, 0)
	$right/right.position = Vector2(region_rect.size.x/4 + region_rect.size.x/8, 0)
	$top/top.position = Vector2(0, -region_rect.size.y/4 + -region_rect.size.y/8)
	$bottom/bottom.position = Vector2(0, region_rect.size.y/4 + region_rect.size.y/8)

func set_rect_uvs():
	var texture_size = texture.get_size()
	var uv_pos = region_rect.position / texture_size
	var uv_size = region_rect.size / texture_size
	var region_uv_data = Vector4(uv_pos.x, uv_pos.y, uv_size.x, uv_size.y)
	material.set("shader_parameter/region_rect_uv_data", region_uv_data)
			
func _on_area_2d_mouse_entered() -> void:
	mouse_inside = true
func _on_area_2d_mouse_exited() -> void:
	mouse_inside = false

func next_to_neighbor(check_whole_piece:bool) -> JigsawPiece:
	var overlapping:Array[Area2D] = $Area2D.get_overlapping_areas()
	var overlapping_left:Array[Area2D] = $left.get_overlapping_areas()
	var overlapping_top:Array[Area2D] = $top.get_overlapping_areas()
	var overlapping_right:Array[Area2D] = $right.get_overlapping_areas()
	var overlapping_bottom:Array[Area2D] = $bottom.get_overlapping_areas()
	
	if check_whole_piece:
		for area in overlapping:
			var other = area.get_parent()
			if other in [top_neighbor, right_neighbor, bottom_neighbor, left_neighbor]:
				return other
		return null
			
	for area in overlapping_left:
		if area.get_parent() == left_neighbor:	return left_neighbor
	for area in overlapping_top:
		if area.get_parent() == top_neighbor:	return top_neighbor
	for area in overlapping_right:
		if area.get_parent() == right_neighbor:	return right_neighbor
	for area in overlapping_bottom:
		if area.get_parent() == bottom_neighbor:	return bottom_neighbor
	return null
