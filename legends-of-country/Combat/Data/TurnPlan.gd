class_name TurnPlan
extends RefCounted
## Kế hoạch một lượt: thứ tự Speed và danh sách đơn vị bỏ hành động do Stagger.
## Caller xử lý pha Clash theo `order` trước, rồi mới xử lý hành động theo `order` và bỏ qua `skipped`.

var order: Array[Combatant] = []
var skipped: Array[Combatant] = []


func can_act(combatant: Combatant) -> bool:
	return not skipped.has(combatant)
