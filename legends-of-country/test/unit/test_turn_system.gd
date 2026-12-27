extends GutTest
## Unit test cho TurnSystem: roll Speed, thứ tự hành động, Stagger mất đúng một lượt, TurnPlan.


func _make_rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_roll_speed_stays_within_base_plus_random_range() -> void:
	var combatant := Combatant.new("a", 5, 2)
	var rng := _make_rng(11)

	for i in 100:
		var speed := TurnSystem.roll_speed(combatant, rng)
		assert_between(speed, 7, 9)


func test_roll_speed_is_never_negative() -> void:
	var combatant := Combatant.new("a", 0, -10)

	assert_eq(TurnSystem.roll_speed(combatant, _make_rng(2)), 0)


func test_higher_speed_acts_first() -> void:
	var slow: Combatant = Combatant.new("slow", 0, 0)
	var fast: Combatant = Combatant.new("fast", 10, 0)
	var combatants: Array[Combatant] = [slow, fast]

	var order := TurnSystem.build_turn_order(combatants, _make_rng(4))

	assert_eq(order[0].id, "fast")
	assert_eq(order[1].id, "slow")


func test_order_contains_every_combatant_once() -> void:
	var combatants: Array[Combatant] = [
		Combatant.new("a", 3, 0),
		Combatant.new("b", 5, 0),
		Combatant.new("c", 4, 0),
		Combatant.new("d", 6, 0),
	]

	var order := TurnSystem.build_turn_order(combatants, _make_rng(8))

	assert_eq(order.size(), 4)
	var ids: Array[String] = []
	for combatant in order:
		ids.append(combatant.id)
	ids.sort()
	assert_eq(ids, ["a", "b", "c", "d"])


func test_same_seed_gives_same_order_even_with_ties() -> void:
	var first_list: Array[Combatant] = [Combatant.new("x", 5, 0), Combatant.new("y", 5, 0)]
	var second_list: Array[Combatant] = [Combatant.new("x", 5, 0), Combatant.new("y", 5, 0)]

	var first := TurnSystem.build_turn_order(first_list, _make_rng(21))
	var second := TurnSystem.build_turn_order(second_list, _make_rng(21))

	assert_eq(first[0].id, second[0].id)
	assert_eq(first[1].id, second[1].id)


func test_stagger_skips_exactly_one_action() -> void:
	var combatant := Combatant.new("a", 5, 0)
	TurnSystem.apply_stagger(combatant)

	assert_true(TurnSystem.consume_stagger(combatant))
	assert_false(TurnSystem.consume_stagger(combatant))


func test_plan_keeps_staggered_combatant_in_order_for_clash() -> void:
	var staggered := Combatant.new("staggered", 5, 0)
	var normal := Combatant.new("normal", 5, 0)
	TurnSystem.apply_stagger(staggered)
	var combatants: Array[Combatant] = [staggered, normal]

	var plan := TurnSystem.plan_turn(combatants, _make_rng(13))

	assert_eq(plan.order.size(), 2)
	assert_true(plan.order.has(staggered))
	assert_false(plan.can_act(staggered))
	assert_true(plan.can_act(normal))


func test_stagger_only_affects_the_next_plan() -> void:
	var combatant := Combatant.new("a", 5, 0)
	var combatants: Array[Combatant] = [combatant]
	TurnSystem.apply_stagger(combatant)

	var first_plan := TurnSystem.plan_turn(combatants, _make_rng(1))
	var second_plan := TurnSystem.plan_turn(combatants, _make_rng(2))

	assert_false(first_plan.can_act(combatant))
	assert_true(second_plan.can_act(combatant))


func test_stagger_applied_after_plan_affects_next_turn() -> void:
	var combatant := Combatant.new("a", 5, 0)
	var combatants: Array[Combatant] = [combatant]

	var plan := TurnSystem.plan_turn(combatants, _make_rng(3))
	TurnSystem.apply_stagger(combatant)
	var next_plan := TurnSystem.plan_turn(combatants, _make_rng(4))

	assert_true(plan.can_act(combatant))
	assert_false(next_plan.can_act(combatant))
