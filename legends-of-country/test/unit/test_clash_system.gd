extends GutTest
## Unit test cho ClashSystem: nhánh hòa (tung lại, break coin, cap 10 lần), Sanity cap ±10 khi hết vòng.


func _make_rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_higher_clash_power_wins_without_reflip_or_break() -> void:
	var attacker := ClashSide.new(10, 0, 1, 0, 0, 0)
	var defender := ClashSide.new(5, 0, 1, 0, 0, 0)

	var result := ClashSystem.resolve(attacker, defender, _make_rng(1))

	assert_eq(result.winner, ClashResult.Winner.ATTACKER)
	assert_eq(result.break_count, 0)
	assert_false(result.reflip_used)


func test_tie_reflips_then_breaks_ten_times_and_both_execute() -> void:
	# coin_bonus = 0 → Clash Power luôn bằng base, nên hòa là chắc chắn.
	var attacker := ClashSide.new(5, 0, 2, 0, 0, 0)
	var defender := ClashSide.new(5, 0, 2, 0, 0, 0)

	var result := ClashSystem.resolve(attacker, defender, _make_rng(7))

	assert_true(result.reflip_used)
	assert_eq(result.break_count, ClashSystem.MAX_BREAK_COINS)
	assert_eq(result.winner, ClashResult.Winner.BOTH)
	# Trong vòng sanity đi tới -40, rồi hết vòng bị kẹp còn -10 (ROUND_CAP).
	assert_eq(result.attacker_sanity, -SanityLedger.ROUND_CAP)
	assert_eq(result.defender_sanity, -SanityLedger.ROUND_CAP)


func test_break_sanity_respects_global_minimum() -> void:
	# Bắt đầu ở -40, break kéo xuống -45 (sàn toàn cục), hết vòng net -5 nên giữ -45.
	var attacker := ClashSide.new(5, 0, 4, 0, -40, 0)
	var defender := ClashSide.new(5, 0, 4, 0, -40, 0)

	var result := ClashSystem.resolve(attacker, defender, _make_rng(3))

	assert_eq(result.attacker_sanity, CoinSystem.SANITY_MIN)
	assert_eq(result.defender_sanity, CoinSystem.SANITY_MIN)


func test_external_ledger_is_not_ended_by_resolve() -> void:
	var attacker := ClashSide.new(5, 0, 2, 0, 0, 0)
	var defender := ClashSide.new(5, 0, 2, 0, 0, 0)
	var attacker_ledger := SanityLedger.new(0)
	attacker_ledger.apply(SanityLedger.ROUND_CAP, SanityChange.Source.EVENT)

	var result := ClashSystem.resolve(attacker, defender, _make_rng(5), attacker_ledger)

	# Sanity trong vòng đi tới -30 (10 - 40). Cap chỉ áp khi caller gọi end_round().
	assert_eq(result.attacker_sanity, 10 - 40)
	attacker_ledger.end_round()
	assert_eq(attacker_ledger.sanity, -SanityLedger.ROUND_CAP)


func test_resolve_does_not_mutate_input_sides() -> void:
	var attacker := ClashSide.new(5, 0, 2, 0, 10, 0)
	var defender := ClashSide.new(5, 0, 2, 0, 10, 0)

	ClashSystem.resolve(attacker, defender, _make_rng(9))

	assert_eq(attacker.sanity, 10)
	assert_eq(defender.sanity, 10)


func test_reflip_chance_uses_level_bonus_capped_at_ten() -> void:
	assert_eq(ClashSystem.reflip_chance(0), 50)
	assert_eq(ClashSystem.reflip_chance(5), 55)
	assert_eq(ClashSystem.reflip_chance(10), 60)
	assert_eq(ClashSystem.reflip_chance(20), 60)


func test_side_clamps_level_and_coin_count() -> void:
	var side := ClashSide.new(5, 0, 9, 0, 0, 99)

	assert_eq(side.coin_count, CoinSystem.COIN_COUNT_MAX)
	assert_eq(side.level, ClashSide.LEVEL_MAX)


func test_same_seed_gives_same_result() -> void:
	var first := ClashSystem.resolve(
			ClashSide.new(8, 3, 2, 0, 5, 4), ClashSide.new(8, 3, 2, 0, -5, 2), _make_rng(42))
	var second := ClashSystem.resolve(
			ClashSide.new(8, 3, 2, 0, 5, 4), ClashSide.new(8, 3, 2, 0, -5, 2), _make_rng(42))

	assert_eq(first.winner, second.winner)
	assert_eq(first.attacker_power, second.attacker_power)
	assert_eq(first.break_count, second.break_count)


func test_result_invariants_hold_across_many_seeds() -> void:
	for seed_value in range(200):
		var result := ClashSystem.resolve(
				ClashSide.new(8, 3, 3, 0, 0, 0), ClashSide.new(8, 3, 3, 0, 0, 0), _make_rng(seed_value))

		assert_between(result.break_count, 0, ClashSystem.MAX_BREAK_COINS)
		assert_between(result.attacker_sanity, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
		assert_between(result.defender_sanity, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
		if result.winner == ClashResult.Winner.ATTACKER:
			assert_gt(result.attacker_power, result.defender_power)
		elif result.winner == ClashResult.Winner.DEFENDER:
			assert_lt(result.attacker_power, result.defender_power)
		else:
			assert_eq(result.attacker_power, result.defender_power)
