extends TextureButton

export var move_time = 1.0

var in_place = false
var _start_position: Vector2
var _start_scale: Vector2
var _start_rotation: float
var _start_index: int
var _tween: Tween


func _ready() -> void:
	var d = rect_size / 2 - rect_pivot_offset
	rect_position += (d * rect_scale).rotated(deg2rad(rect_rotation)) - d
	rect_pivot_offset = rect_size / 2

	_start_position = rect_position
	_start_scale = rect_scale
	_start_rotation = rect_rotation
	_start_index = get_index()
	_tween = Tween.new()
	add_child(_tween)


func go_to_spot(spot: Control) -> void:
	in_place = true
	get_parent().move_child(self, get_parent().get_child_count() - 2)
	var s = min(spot.rect_size.x / rect_size.x, spot.rect_size.y / rect_size.y)
	var target = spot.rect_position + spot.rect_size / 2 - rect_pivot_offset
	_animate(target, Vector2(s, s), 0.0)


func go_back() -> void:
	in_place = false
	get_parent().move_child(self, _start_index)
	_animate(_start_position, _start_scale, _start_rotation)


func _animate(pos: Vector2, scale: Vector2, rotation: float) -> void:
	_tween.stop_all()
	_tween.interpolate_property(self, "rect_position", rect_position, pos, move_time, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_tween.interpolate_property(self, "rect_scale", rect_scale, scale, move_time, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_tween.interpolate_property(self, "rect_rotation", rect_rotation, rotation, move_time, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_tween.start()
