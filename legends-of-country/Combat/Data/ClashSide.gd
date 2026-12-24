class_name ClashSide
extends RefCounted
## Dữ liệu một bên khi Clash. Là value object: ClashSystem không sửa đối tượng này.

const LEVEL_MIN := 0
const LEVEL_MAX := 20

var base_clash: int
var coin_bonus: int
var coin_count: int
var modifier: int
var sanity: int
var level: int


func _init(
		p_base_clash: int = 0,
		p_coin_bonus: int = 0,
		p_coin_count: int = 1,
		p_modifier: int = 0,
		p_sanity: int = 0,
		p_level: int = 0) -> void:
	base_clash = p_base_clash
	coin_bonus = p_coin_bonus
	coin_count = clampi(p_coin_count, CoinSystem.COIN_COUNT_MIN, CoinSystem.COIN_COUNT_MAX)
	modifier = p_modifier
	sanity = clampi(p_sanity, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
	level = clampi(p_level, LEVEL_MIN, LEVEL_MAX)
