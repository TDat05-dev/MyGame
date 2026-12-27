extends GutTest
## Unit test cho StatusSystem: Giáp tăng tầng, tối đa 3, làm mới thời lượng, hết hạn sau 2 lượt.


func test_apply_adds_one_stack() -> void:
	var state := GiapState.new()

	StatusSystem.apply_giap(state)

	assert_eq(state.stacks, 1)
	assert_eq(state.turns_left, StatusSystem.GIAP_DURATION_TURNS)


func test_stacks_are_capped_at_max() -> void:
	var state := GiapState.new()

	for i in 5:
		StatusSystem.apply_giap(state)

	assert_eq(state.stacks, DamageCalculator.GIAP_MAX_STACKS)


func test_apply_refreshes_duration() -> void:
	var state := GiapState.new()
	StatusSystem.apply_giap(state)
	StatusSystem.tick_end_of_turn(state)

	StatusSystem.apply_giap(state)

	assert_eq(state.turns_left, StatusSystem.GIAP_DURATION_TURNS)


func test_giap_expires_after_two_turns() -> void:
	var state := GiapState.new()
	StatusSystem.apply_giap(state)

	assert_false(StatusSystem.tick_end_of_turn(state))
	assert_true(StatusSystem.tick_end_of_turn(state))
	assert_eq(state.stacks, 0)
	assert_eq(state.turns_left, 0)


func test_tick_without_giap_does_nothing() -> void:
	var state := GiapState.new()

	assert_false(StatusSystem.tick_end_of_turn(state))
	assert_eq(state.stacks, 0)


func test_damage_multiplier_follows_stacks() -> void:
	var state := GiapState.new()
	assert_almost_eq(StatusSystem.damage_multiplier(state), 1.0, 0.0001)

	StatusSystem.apply_giap(state)
	StatusSystem.apply_giap(state)
	StatusSystem.apply_giap(state)

	assert_almost_eq(StatusSystem.damage_multiplier(state), 0.7, 0.0001)
