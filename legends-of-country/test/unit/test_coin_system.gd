extends GutTest
## Kiểm thử CoinSystem theo các ví dụ trong GDD mục 4.

var _rng: RandomNumberGenerator


func before_each() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = 12345


# --- Tỉ lệ Heads (GDD mục 4.2) ---

func test_heads_chance_at_zero_sanity_is_50() -> void:
	assert_eq(CoinSystem.heads_chance(0), 50)


func test_heads_chance_matches_gdd_table() -> void:
	var cases := {-45: 5, -30: 20, -10: 40, 0: 50, 10: 60, 30: 80, 45: 95}
	for sanity in cases:
		assert_eq(CoinSystem.heads_chance(sanity), cases[sanity], "Sanity %d" % sanity)


func test_heads_chance_clamps_sanity_below_minimum() -> void:
	assert_eq(CoinSystem.heads_chance(-100), 5)


func test_heads_chance_clamps_sanity_above_maximum() -> void:
	assert_eq(CoinSystem.heads_chance(100), 95)


# --- Skill Power (GDD mục 4.1) ---

func test_skill_power_matches_gdd_example() -> void:
	# Base 5, 3 Coin, mỗi Coin thành công +3. Kết quả H, H, T = 5 + 3 + 3 = 11.
	var results: Array[bool] = [true, true, false]
	assert_eq(CoinSystem.skill_power(5, 3, results), 11)


func test_skill_power_with_all_tails_equals_base() -> void:
	var results: Array[bool] = [false, false, false]
	assert_eq(CoinSystem.skill_power(5, 3, results), 5)


# --- Tung Coin ---

func test_roll_coins_returns_requested_count() -> void:
	assert_eq(CoinSystem.roll_coins(_rng, 0, 3).size(), 3)


func test_roll_coins_clamps_count_to_minimum_one() -> void:
	assert_eq(CoinSystem.roll_coins(_rng, 0, 0).size(), 1)


func test_roll_coins_clamps_count_to_maximum_four() -> void:
	assert_eq(CoinSystem.roll_coins(_rng, 0, 9).size(), 4)


func test_same_seed_gives_same_results() -> void:
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 999
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 999
	assert_eq(CoinSystem.roll_coins(rng_a, 10, 4), CoinSystem.roll_coins(rng_b, 10, 4))


func test_heads_frequency_is_close_to_chance() -> void:
	# Sanity 0 → 50%. Với 10000 lần tung, tần suất phải nằm trong khoảng 47%–53%.
	var heads := 0
	var trials := 10000
	for i in trials:
		if CoinSystem.flip(_rng, 0):
			heads += 1
	var ratio := float(heads) / trials
	assert_between(ratio, 0.47, 0.53)
