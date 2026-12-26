class_name DamageCalculator
extends RefCounted
## Tính sát thương theo GDD: Power × (ATK/100) × [100/(100+DEF)] × Element × Status.
## Trả về số nguyên, làm tròn xuống. Thuần logic, không phụ thuộc Scene.

const GIAP_REDUCTION_PER_STACK := 0.10
const GIAP_MAX_STACKS := 3
## Số dư nhỏ để sai số dấu phẩy động (ví dụ 100 × 0.7 = 69.999...) không làm mất 1 điểm sát thương.
const FLOAT_EPSILON := 0.000001


## Hệ số nhân sát thương nhận từ Giáp: 1 - 0.1 × số tầng. Tầng bị kẹp ở 0..3, nên giảm tối đa 30%.
static func giap_multiplier(stacks: int) -> float:
	var clamped_stacks := clampi(stacks, 0, GIAP_MAX_STACKS)
	return 1.0 - GIAP_REDUCTION_PER_STACK * clamped_stacks


## Power, ATK, DEF âm được đưa về 0. Element và Status âm cũng được đưa về 0.
static func calculate(
		power: int,
		attack: int,
		defense: int,
		element_multiplier: float = 1.0,
		status_multiplier: float = 1.0) -> int:
	var safe_power := maxi(power, 0)
	var safe_attack := maxi(attack, 0)
	var safe_defense := maxi(defense, 0)
	var safe_element := maxf(element_multiplier, 0.0)
	var safe_status := maxf(status_multiplier, 0.0)

	var attack_factor := float(safe_attack) / 100.0
	var defense_factor := 100.0 / (100.0 + float(safe_defense))
	var raw_damage := float(safe_power) * attack_factor * defense_factor * safe_element * safe_status
	return floori(raw_damage + FLOAT_EPSILON)
