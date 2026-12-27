class_name SkillData
extends Resource
## Dữ liệu tĩnh của một kỹ năng (Resource .tres). Không chứa trạng thái trận.
## element lưu giá trị ElementSystem.Element; để int để Resource export ổn định.

@export var skill_name: String = ""
@export var element: int = ElementSystem.Element.KIM
@export var base_power: int = 0
@export var coin_count: int = 1
@export var coin_power: int = 0
@export var base_clash: int = 0
## Lượng Stagger gây ra cho mục tiêu khi kỹ năng trúng.
@export var stagger_damage: int = 0
## Kỹ năng có cấp một tầng Giáp cho người dùng khi thực hiện.
@export var grants_giap: bool = false


func is_valid() -> bool:
	return ElementSystem.is_valid(element) \
		and coin_count >= CoinSystem.COIN_COUNT_MIN \
		and coin_count <= CoinSystem.COIN_COUNT_MAX \
		and base_power >= 0 \
		and stagger_damage >= 0
