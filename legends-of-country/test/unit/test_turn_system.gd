extends GutTest
## Unit test cho TurnSystem: roll Speed, thứ tự hành động, Stagger mất đúng một lượt.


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


func test_stagger_does_not_remove_combatant_from_order() -> void:
	var staggered := Combatant.new("staggered", 5, 0)
	var normal := Combatant.new("normal", 5, 0)
	TurnSystem.apply_stagger(staggered)
	var combatants: Array[Combatant] = [staggered, normal]

	var order := TurnSystem.build_turn_order(combatants, _make_rng(13))

	assert_eq(order.size(), 2)
	assert_true(order.has(staggered))
