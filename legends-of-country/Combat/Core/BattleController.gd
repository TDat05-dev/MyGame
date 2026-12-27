class_name BattleController
extends RefCounted
## Điều phối một trận. Mỗi lượt chạy theo thứ tự:
## Speed (TurnSystem.plan_turn) → Clash (ClashSystem) → hành động (DamageCalculator) → kết thúc lượt.
##
## Quy ước tích hợp (đã chốt trong phiên, có thể đổi sau khi playtest):
## - Clash xảy ra khi hai bên chọn nhau làm mục tiêu trực tiếp.
## - Bên thắng Clash được thực hiện skill, bên thua bị hủy skill. Hòa (BOTH) thì cả hai cùng thực hiện.
## - Stagger làm mất hành động của lượt, nhưng vẫn tham gia Clash (theo TurnSystem).
## - Sát thương không Clash: mục tiêu không có skill đối đầu nên dùng cặp nguyên tố cao nhất.
## - Mục tiêu đang Stagger lúc bắt đầu lượt thì dùng cặp nguyên tố cao nhất (ElementSystem).

var players: Array[BattleUnit] = []
var enemies: Array[BattleUnit] = []

var _rng: RandomNumberGenerator
var _unit_by_combatant: Dictionary = {}


func _init(p_players: Array[BattleUnit], p_enemies: Array[BattleUnit], p_rng: RandomNumberGenerator) -> void:
	assert(p_rng != null, "BattleController cần RNG")
	players = p_players
	enemies = p_enemies
	_rng = p_rng
	for unit in _all_units():
		_unit_by_combatant[unit.combatant] = unit


## Chạy một lượt. player_actions là mảng Dictionary {unit: BattleUnit, skill_index: int, target: BattleUnit}.
## Hành động không hợp lệ (đơn vị chết, skill sai chỉ số, mục tiêu không hợp lệ) bị bỏ qua.
## Kẻ địch tự chọn skill và mục tiêu bằng RNG.
func play_round(player_actions: Array[Dictionary]) -> RoundReport:
	var report := RoundReport.new()
	var actions := _build_actions(player_actions)
	var staggered := _staggered_units()
	var plan := TurnSystem.plan_turn(_alive_combatants(), _rng)

	_resolve_clashes(plan, actions, report)
	_execute_actions(plan, actions, staggered, report)
	_end_round()

	report.finished = is_finished()
	report.winner = _winner_side()
	return report


func is_finished() -> bool:
	return _alive(players).is_empty() or _alive(enemies).is_empty()


func _build_actions(player_actions: Array[Dictionary]) -> Dictionary:
	var actions := {}
	for entry in player_actions:
		var unit: BattleUnit = entry.get("unit")
		var skill_index: int = entry.get("skill_index", -1)
		var target: BattleUnit = entry.get("target")
		if unit == null or not players.has(unit) or not unit.is_alive():
			continue
		if skill_index < 0 or skill_index >= unit.data.skills.size():
			continue
		if target == null or not enemies.has(target) or not target.is_alive():
			continue
		actions[unit] = _make_action(unit, unit.data.skills[skill_index], target)

	for enemy in enemies:
		if not enemy.is_alive() or enemy.data.skills.is_empty():
			continue
		var alive_players := _alive(players)
		if alive_players.is_empty():
			break
		var skill: SkillData = enemy.data.skills[_rng.randi_range(0, enemy.data.skills.size() - 1)]
		var target_unit: BattleUnit = alive_players[_rng.randi_range(0, alive_players.size() - 1)]
		actions[enemy] = _make_action(enemy, skill, target_unit)
	return actions


func _make_action(actor: BattleUnit, skill: SkillData, target: BattleUnit) -> Dictionary:
	return {"actor": actor, "skill": skill, "target": target, "canceled": false, "paired": false}


## Ghép cặp Clash: người chơi chọn kẻ địch làm mục tiêu, và kẻ địch cũng chọn người đó.
func _resolve_clashes(plan: TurnPlan, actions: Dictionary, report: RoundReport) -> void:
	for combatant in plan.order:
		var actor: BattleUnit = _unit_by_combatant[combatant]
		if actor.is_enemy or not actions.has(actor):
			continue
		var action: Dictionary = actions[actor]
		if action["paired"]:
			continue
		var target: BattleUnit = action["target"]
		if not actions.has(target):
			continue
		var counter: Dictionary = actions[target]
		if counter["paired"] or counter["target"] != actor:
			continue

		action["paired"] = true
		counter["paired"] = true
		var result := _resolve_clash(action, counter)
		report.clash_results.append(result)
		match result.winner:
			ClashResult.Winner.ATTACKER:
				counter["canceled"] = true
			ClashResult.Winner.DEFENDER:
				action["canceled"] = true


func _resolve_clash(player_action: Dictionary, enemy_action: Dictionary) -> ClashResult:
	var player_unit: BattleUnit = player_action["actor"]
	var enemy_unit: BattleUnit = enemy_action["actor"]
	var player_skill: SkillData = player_action["skill"]
	var enemy_skill: SkillData = enemy_action["skill"]

	var attacker := _clash_side(player_unit, player_skill,
		ElementSystem.relation_multiplier(player_skill.element, enemy_skill.element))
	var defender := _clash_side(enemy_unit, enemy_skill,
		ElementSystem.relation_multiplier(enemy_skill.element, player_skill.element))
	return ClashSystem.resolve(attacker, defender, _rng, player_unit.ledger, enemy_unit.ledger)


func _clash_side(unit: BattleUnit, skill: SkillData, element_multiplier: float) -> ClashSide:
	return ClashSide.new(
		skill.base_clash,
		skill.coin_power,
		skill.coin_count,
		0,
		unit.ledger.sanity,
		unit.level,
		element_multiplier)


func _execute_actions(plan: TurnPlan, actions: Dictionary, staggered: Array[BattleUnit], report: RoundReport) -> void:
	for combatant in plan.order:
		var actor: BattleUnit = _unit_by_combatant[combatant]
		if not actions.has(actor):
			continue
		var action: Dictionary = actions[actor]
		if action["canceled"] or not plan.can_act(combatant) or not actor.is_alive():
			continue
		var target: BattleUnit = action["target"]
		if not target.is_alive():
			continue
		_apply_hit(action, staggered.has(target), report)


func _apply_hit(action: Dictionary, target_staggered: bool, report: RoundReport) -> void:
	var actor: BattleUnit = action["actor"]
	var target: BattleUnit = action["target"]
	var skill: SkillData = action["skill"]

	var results := CoinSystem.roll_coins(_rng, actor.ledger.sanity, skill.coin_count)
	var power := CoinSystem.skill_power(skill.base_power, skill.coin_power, results)
	var element_multiplier := ElementSystem.damage_multiplier(
		skill.element, target.data.elements, target_staggered)
	var status_multiplier := StatusSystem.damage_multiplier(target.giap)
	var damage := DamageCalculator.calculate(
		power, actor.data.attack, target.data.defense, element_multiplier, status_multiplier)

	target.hp = maxi(target.hp - damage, 0)
	report.hits.append({
		"attacker": actor.data.display_name,
		"target": target.data.display_name,
		"skill": skill.skill_name,
		"damage": damage,
	})

	_apply_stagger_damage(target, skill.stagger_damage)
	if skill.grants_giap:
		StatusSystem.apply_giap(actor.giap)


func _apply_stagger_damage(target: BattleUnit, amount: int) -> void:
	if amount <= 0:
		return
	target.stagger_gauge -= amount
	if target.stagger_gauge <= 0:
		TurnSystem.apply_stagger(target.combatant)
		target.stagger_gauge = target.data.max_stagger


func _end_round() -> void:
	for unit in _all_units():
		if unit.is_alive():
			StatusSystem.tick_end_of_turn(unit.giap)
		unit.ledger.end_round()


func _winner_side() -> String:
	if _alive(enemies).is_empty() and not _alive(players).is_empty():
		return "players"
	if _alive(players).is_empty():
		return "enemies"
	return ""


func _staggered_units() -> Array[BattleUnit]:
	var result: Array[BattleUnit] = []
	for unit in _all_units():
		if unit.combatant.stagger_pending:
			result.append(unit)
	return result


func _alive_combatants() -> Array[Combatant]:
	var result: Array[Combatant] = []
	for unit in _all_units():
		if unit.is_alive():
			result.append(unit.combatant)
	return result


func _all_units() -> Array[BattleUnit]:
	var result: Array[BattleUnit] = []
	result.append_array(players)
	result.append_array(enemies)
	return result


func _alive(units: Array[BattleUnit]) -> Array[BattleUnit]:
	var result: Array[BattleUnit] = []
	for unit in units:
		if unit.is_alive():
			result.append(unit)
	return result
