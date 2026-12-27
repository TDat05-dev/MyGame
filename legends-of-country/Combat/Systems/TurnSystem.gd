class_name TurnSystem
extends RefCounted
## Thứ tự hành động theo Speed và xử lý Stagger (decisions.md mục 4 và 7).
## Speed = Base + Random(0–2) + Modifier, không âm. Speed cao hành động trước.
## Hòa Speed thì thứ tự được random bằng RNG nên vẫn tái lập được khi dùng cùng seed.
## Stagger làm mất hành động của lượt kế tiếp, không mất Clash.
## Dùng plan_turn để lấy kế hoạch lượt: caller xử lý Clash trước, rồi mới đến hành động.

const SPEED_RANDOM_MIN := 0
const SPEED_RANDOM_MAX := 2


static func roll_speed(combatant: Combatant, rng: RandomNumberGenerator) -> int:
	var roll := rng.randi_range(SPEED_RANDOM_MIN, SPEED_RANDOM_MAX)
	return maxi(combatant.base_speed + roll + combatant.speed_modifier, 0)


## Roll Speed cho từng đơn vị rồi trả về thứ tự hành động, Speed cao trước.
static func build_turn_order(combatants: Array[Combatant], rng: RandomNumberGenerator) -> Array[Combatant]:
	assert(rng != null, "Cần RNG để roll Speed")

	var entries: Array[Dictionary] = []
	for combatant in combatants:
		combatant.speed = roll_speed(combatant, rng)
		entries.append({"combatant": combatant, "tiebreak": rng.randf()})

	entries.sort_custom(_compare_entries)

	var order: Array[Combatant] = []
	for entry in entries:
		order.append(entry["combatant"])
	return order


## Tạo kế hoạch lượt. Stagger được tiêu thụ ở đây nên đơn vị bị Stagger vẫn có mặt trong `order`
## (để tham gia Clash) nhưng nằm trong `skipped` (không có hành động).
## Stagger áp dụng sau khi kế hoạch được tạo sẽ ảnh hưởng lượt kế tiếp.
static func plan_turn(combatants: Array[Combatant], rng: RandomNumberGenerator) -> TurnPlan:
	var plan := TurnPlan.new()
	plan.order = build_turn_order(combatants, rng)
	for combatant in plan.order:
		if consume_stagger(combatant):
			plan.skipped.append(combatant)
	return plan


## Đánh dấu Stagger. Hiệu lực áp dụng cho lượt kế tiếp của đơn vị này.
static func apply_stagger(combatant: Combatant) -> void:
	combatant.stagger_pending = true


## Trả về true nếu đơn vị phải bỏ hành động của lượt này, đồng thời xóa cờ Stagger.
static func consume_stagger(combatant: Combatant) -> bool:
	if not combatant.stagger_pending:
		return false
	combatant.stagger_pending = false
	return true


static func _compare_entries(a: Dictionary, b: Dictionary) -> bool:
	var speed_a: int = a["combatant"].speed
	var speed_b: int = b["combatant"].speed
	if speed_a != speed_b:
		return speed_a > speed_b
	return a["tiebreak"] > b["tiebreak"]
