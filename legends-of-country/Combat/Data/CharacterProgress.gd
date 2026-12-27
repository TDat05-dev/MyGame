class_name CharacterProgress
extends RefCounted
## Tiến trình của một tướng: cấp độ, EXP và tiền. Được LevelSystem thay đổi.

var level: int
var exp_points: int
var gold: int


func _init(p_level: int = 1, p_exp: int = 0, p_gold: int = 0) -> void:
	level = clampi(p_level, LevelSystem.MIN_LEVEL, LevelSystem.MAX_LEVEL)
	exp_points = maxi(p_exp, 0)
	gold = maxi(p_gold, 0)
