class_name StatusSystem
extends RefCounted
## Quản lý trạng thái Giáp (changelog v1.1 mục 3): mỗi tầng giảm 10% sát thương nhận,
## tối đa 3 tầng, hết hạn sau 2 lượt.
## Giả định: mỗi lần nhận Giáp thêm 1 tầng và làm mới thời lượng về 2 lượt.

const GIAP_DURATION_TURNS := 2


## Thêm một tầng Giáp (kẹp ở mức tối đa) và làm mới thời lượng.
static func apply_giap(state: GiapState) -> void:
	state.stacks = mini(state.stacks + 1, DamageCalculator.GIAP_MAX_STACKS)
	state.turns_left = GIAP_DURATION_TURNS


## Gọi khi kết thúc lượt của đơn vị. Trả về true nếu Giáp vừa hết hạn.
static func tick_end_of_turn(state: GiapState) -> bool:
	if state.stacks == 0:
		return false
	state.turns_left -= 1
	if state.turns_left > 0:
		return false
	state.stacks = 0
	state.turns_left = 0
	return true


## Hệ số nhân sát thương nhận. Truyền vào `DamageCalculator.calculate` ở tham số status.
static func damage_multiplier(state: GiapState) -> float:
	return DamageCalculator.giap_multiplier(state.stacks)
