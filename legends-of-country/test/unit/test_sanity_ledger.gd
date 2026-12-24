extends GutTest
## Unit test cho SanityLedger: thay đổi trong vòng không bị cap, cap ±10 áp khi end_round, kẹp -45..45, nhật ký.


func test_change_within_round_is_applied_without_cap() -> void:
	var ledger := SanityLedger.new(0)

	assert_eq(ledger.apply(15, SanityChange.Source.EVENT), 15)
	assert_eq(ledger.sanity, 15)


func test_end_round_caps_net_gain_at_plus_ten() -> void:
	var ledger := SanityLedger.new(0)
	ledger.apply(15, SanityChange.Source.EVENT)

	var trimmed := ledger.end_round()

	assert_eq(trimmed, -5)
	assert_eq(ledger.sanity, 10)


func test_end_round_caps_net_loss_at_minus_ten() -> void:
	var ledger := SanityLedger.new(0)
	ledger.apply(-8, SanityChange.Source.BREAK_COIN)
	ledger.apply(-8, SanityChange.Source.BREAK_COIN)

	ledger.end_round()

	assert_eq(ledger.sanity, -10)


func test_end_round_does_not_trim_change_within_cap() -> void:
	var ledger := SanityLedger.new(0)
	ledger.apply(6, SanityChange.Source.EVENT)

	assert_eq(ledger.end_round(), 0)
	assert_eq(ledger.sanity, 6)


func test_next_round_measures_cap_from_round_start() -> void:
	var ledger := SanityLedger.new(0)
	ledger.apply(15, SanityChange.Source.EVENT)
	ledger.end_round()

	ledger.apply(5, SanityChange.Source.EVENT)
	ledger.end_round()

	assert_eq(ledger.sanity, 15)


func test_sanity_is_clamped_to_global_range_during_round() -> void:
	var ledger := SanityLedger.new(40)

	assert_eq(ledger.apply(10, SanityChange.Source.EVENT), 5)
	assert_eq(ledger.sanity, CoinSystem.SANITY_MAX)


func test_constructor_clamps_initial_sanity() -> void:
	var ledger := SanityLedger.new(99)

	assert_eq(ledger.sanity, CoinSystem.SANITY_MAX)


func test_history_records_requested_and_applied() -> void:
	var ledger := SanityLedger.new(0)

	ledger.apply(15, SanityChange.Source.EVENT)

	assert_eq(ledger.history.size(), 1)
	assert_eq(ledger.history[0].source, SanityChange.Source.EVENT)
	assert_eq(ledger.history[0].requested, 15)
	assert_eq(ledger.history[0].applied, 15)


func test_end_round_records_trim_in_history() -> void:
	var ledger := SanityLedger.new(0)
	ledger.apply(15, SanityChange.Source.EVENT)

	ledger.end_round()

	assert_eq(ledger.history.size(), 2)
	assert_eq(ledger.history[1].source, SanityChange.Source.ROUND_CAP)
	assert_eq(ledger.history[1].applied, -5)
