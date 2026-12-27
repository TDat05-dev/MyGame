extends GutTest
## Unit test cho LevelSystem: thưởng sau trận, nâng cấp, giới hạn cấp. Con số là placeholder.


func test_new_progress_clamps_level_into_range() -> void:
	assert_eq(CharacterProgress.new(0).level, LevelSystem.MIN_LEVEL)
	assert_eq(CharacterProgress.new(999).level, LevelSystem.MAX_LEVEL)


func test_win_grants_exp_and_gold() -> void:
	var progress := CharacterProgress.new()

	LevelSystem.apply_battle_result(progress, true, false)

	assert_eq(progress.exp_points, LevelSystem.WIN_EXP)
	assert_eq(progress.gold, LevelSystem.WIN_GOLD)


func test_boss_win_grants_multiplied_reward() -> void:
	var progress := CharacterProgress.new()

	LevelSystem.apply_battle_result(progress, true, true)

	assert_eq(progress.exp_points, LevelSystem.WIN_EXP * LevelSystem.BOSS_REWARD_MULTIPLIER)
	assert_eq(progress.gold, LevelSystem.WIN_GOLD * LevelSystem.BOSS_REWARD_MULTIPLIER)


func test_loss_grants_nothing() -> void:
	var progress := CharacterProgress.new()

	LevelSystem.apply_battle_result(progress, false, true)

	assert_eq(progress.exp_points, 0)
	assert_eq(progress.gold, 0)


func test_upgrade_cost_scales_with_level() -> void:
	assert_eq(LevelSystem.upgrade_exp_cost(2), 2 * LevelSystem.UPGRADE_EXP_PER_LEVEL)
	assert_eq(LevelSystem.upgrade_gold_cost(2), 2 * LevelSystem.UPGRADE_GOLD_PER_LEVEL)


func test_upgrade_fails_without_enough_resources_and_keeps_state() -> void:
	var progress := CharacterProgress.new(1, LevelSystem.upgrade_exp_cost(1) - 1, LevelSystem.upgrade_gold_cost(1))

	assert_false(LevelSystem.upgrade(progress))
	assert_eq(progress.level, 1)
	assert_eq(progress.exp_points, LevelSystem.upgrade_exp_cost(1) - 1)


func test_upgrade_consumes_costs_and_increments_level() -> void:
	var progress := CharacterProgress.new(1, LevelSystem.upgrade_exp_cost(1), LevelSystem.upgrade_gold_cost(1))

	assert_true(LevelSystem.upgrade(progress))
	assert_eq(progress.level, 2)
	assert_eq(progress.exp_points, 0)
	assert_eq(progress.gold, 0)


func test_cannot_upgrade_past_max_level() -> void:
	var progress := CharacterProgress.new(LevelSystem.MAX_LEVEL, 999999, 999999)

	assert_false(LevelSystem.upgrade(progress))
	assert_eq(progress.level, LevelSystem.MAX_LEVEL)
