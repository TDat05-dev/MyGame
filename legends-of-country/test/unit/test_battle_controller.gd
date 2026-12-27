extends GutTest


func _skill(
		skill_name: String,
		element: int,
		base_power: int,
		base_clash: int = 0,
		stagger_damage: int = 0) -> SkillData:
	var skill := SkillData.new()
	skill.skill_name = skill_name
	skill.element = element
	skill.base_power = base_power
	skill.base_clash = base_clash
	skill.coin_count = 1
	skill.coin_power = 0
	skill.stagger_damage = stagger_damage
	return skill


func _character(
		display_name: String,
		skills: Array[SkillData],
		max_hp: int = 100,
		max_stagger: int = 30,
		element: int = ElementSystem.Element.KIM) -> CharacterData:
	var elements: Array[int] = [element]
	var data := CharacterData.new()
	data.display_name = display_name
	data.elements = elements
	data.max_hp = max_hp
	data.attack = 100
	data.defense = 0
	data.base_speed = 5
	data.max_stagger = max_stagger
	data.skills = skills
	return data


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## Người chơi có một skill; kẻ địch có skill nếu được truyền vào, không thì đứng im.
func _duel(player_skill: SkillData, enemy_skill: SkillData) -> Dictionary:
	var player_skills: Array[SkillData] = [player_skill]
	var enemy_skills: Array[SkillData] = []
	if enemy_skill != null:
		enemy_skills.append(enemy_skill)
	var player := BattleUnit.new(_character("Người chơi", player_skills), false)
	var enemy := BattleUnit.new(_character("Kẻ địch", enemy_skills), true)
	return {"player": player, "enemy": enemy}


func _controller(player: BattleUnit, enemy: BattleUnit, seed_value: int = 1) -> BattleController:
	var players: Array[BattleUnit] = [player]
	var enemies: Array[BattleUnit] = [enemy]
	return BattleController.new(players, enemies, _rng(seed_value))


func _attack(player: BattleUnit, enemy: BattleUnit) -> Array[Dictionary]:
	var actions: Array[Dictionary] = [{"unit": player, "skill_index": 0, "target": enemy}]
	return actions


func test_don_danh_gay_sat_thuong_dung_cong_thuc() -> void:
	var units := _duel(_skill("Đánh", ElementSystem.Element.KIM, 10), null)
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	var report := _controller(player, enemy).play_round(_attack(player, enemy))
	assert_eq(enemy.hp, 90)
	assert_eq(report.hits.size(), 1)
	assert_eq(report.hits[0]["damage"], 10)


func test_giap_cua_muc_tieu_giam_sat_thuong() -> void:
	var units := _duel(_skill("Đánh", ElementSystem.Element.KIM, 10), null)
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	StatusSystem.apply_giap(enemy.giap)
	_controller(player, enemy).play_round(_attack(player, enemy))
	assert_eq(enemy.hp, 91, "Giáp 1 tầng giảm 10%: 10 × 0.9 = 9")


func test_don_vi_bi_stagger_bo_hanh_dong() -> void:
	var units := _duel(_skill("Đánh", ElementSystem.Element.KIM, 10), null)
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	TurnSystem.apply_stagger(player.combatant)
	var report := _controller(player, enemy).play_round(_attack(player, enemy))
	assert_eq(enemy.hp, 100)
	assert_eq(report.hits.size(), 0)


func test_gauge_stagger_cap_thi_muc_tieu_bi_stagger() -> void:
	var units := _duel(_skill("Đánh mạnh", ElementSystem.Element.KIM, 1, 0, 30), null)
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	_controller(player, enemy).play_round(_attack(player, enemy))
	assert_true(enemy.combatant.stagger_pending, "Gauge về 0 thì kẻ địch bị Stagger")
	assert_eq(enemy.stagger_gauge, enemy.data.max_stagger, "Gauge được đặt lại sau khi Stagger")


func test_clash_ben_thang_van_trung_ben_thua_bi_huy() -> void:
	var units := _duel(
		_skill("Chém", ElementSystem.Element.KIM, 10, 20),
		_skill("Đỡ", ElementSystem.Element.KIM, 10, 5))
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	var actions: Array[Dictionary] = [{"unit": player, "skill_index": 0, "target": enemy}]
	var report := _controller(player, enemy).play_round(actions)

	assert_eq(report.clash_results.size(), 1)
	assert_eq(report.clash_results[0].winner, ClashResult.Winner.ATTACKER)
	assert_eq(enemy.hp, 90, "Skill của người chơi thắng vẫn trúng")
	assert_eq(player.hp, 100, "Skill của kẻ địch bị hủy nên không gây sát thương")


func test_tran_ket_thuc_khi_ben_dich_het_mau() -> void:
	var units := _duel(_skill("Kết liễu", ElementSystem.Element.KIM, 10), null)
	var player: BattleUnit = units["player"]
	var enemy: BattleUnit = units["enemy"]
	enemy.hp = 1
	var controller := _controller(player, enemy)
	var report := controller.play_round(_attack(player, enemy))
	assert_true(report.finished)
	assert_eq(report.winner, "players")
	assert_true(controller.is_finished())


func test_tran_day_du_co_seed_lap_lai_duoc() -> void:
	var first := _run_full_battle(2024)
	var second := _run_full_battle(2024)
	assert_true(first["finished"], "Trận phải kết thúc trong giới hạn lượt")
	assert_eq(first["rounds"], second["rounds"])
	assert_eq(first["hp"], second["hp"])


## Chạy một trận đầy đủ: người chơi luôn dùng skill 0 vào kẻ địch còn sống đầu tiên.
func _run_full_battle(seed_value: int) -> Dictionary:
	var players: Array[BattleUnit] = []
	var enemies: Array[BattleUnit] = []
	for i in 2:
		var player_skills: Array[SkillData] = [_skill("Đánh %d" % i, ElementSystem.Element.KIM, 12, 6, 10)]
		players.append(BattleUnit.new(_character("Anh hùng %d" % i, player_skills, 80), false))
	for i in 2:
		var enemy_skills: Array[SkillData] = [_skill("Tấn công %d" % i, ElementSystem.Element.MOC, 8, 4, 8)]
		enemies.append(BattleUnit.new(
			_character("Địch %d" % i, enemy_skills, 60, 30, ElementSystem.Element.MOC), true))

	var controller := BattleController.new(players, enemies, _rng(seed_value))
	var rounds := 0
	var finished := false
	while rounds < 200 and not finished:
		var target := _first_alive(enemies)
		var actions: Array[Dictionary] = []
		if target != null:
			for player in players:
				if player.is_alive():
					actions.append({"unit": player, "skill_index": 0, "target": target})
		var report := controller.play_round(actions)
		rounds += 1
		finished = report.finished

	var hp: Array[int] = []
	for unit in players:
		hp.append(unit.hp)
	for unit in enemies:
		hp.append(unit.hp)
	return {"finished": finished, "rounds": rounds, "hp": hp}


func _first_alive(units: Array[BattleUnit]) -> BattleUnit:
	for unit in units:
		if unit.is_alive():
			return unit
	return null
