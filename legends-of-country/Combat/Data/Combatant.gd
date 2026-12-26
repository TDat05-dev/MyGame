class_name Combatant
extends RefCounted
## Thông tin tốc độ và trạng thái lượt của một đơn vị trong trận.

var id: String
var base_speed: int
var speed_modifier: int
var speed: int = 0
var stagger_pending: bool = false


func _init(p_id: String = "", p_base_speed: int = 0, p_speed_modifier: int = 0) -> void:
	id = p_id
	base_speed = maxi(p_base_speed, 0)
	speed_modifier = p_speed_modifier
