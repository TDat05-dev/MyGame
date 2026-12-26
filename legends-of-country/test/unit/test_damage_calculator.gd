extends GutTest
## Unit test cho DamageCalculator: công thức GDD, làm tròn xuống, Giáp, và đầu vào âm.


func test_formula_with_neutral_defense_equals_power() -> void:
	assert_eq(DamageCalculator.calculate(20, 100, 0), 20)


func test_defense_100_halves_damage() -> void:
	# 100 × 1 × [100 / (100 + 100)] = 50
	assert_eq(DamageCalculator.calculate(100, 100, 100), 50)


func test_attack_scales_damage_linearly() -> void:
	# ATK 200 nhân đôi sát thương
	assert_eq(DamageCalculator.calculate(50, 200, 0), 100)


func test_element_and_status_multiply_into_result() -> void:
	# 100 × 1.5 × 0.5 = 75
	assert_eq(DamageCalculator.calculate(100, 100, 0, 1.5, 0.5), 75)


func test_result_rounds_down() -> void:
	# 10 × 0.99 = 9.9 → 9
	assert_eq(DamageCalculator.calculate(10, 100, 0, 1.0, 0.99), 9)


func test_negative_inputs_are_treated_as_zero() -> void:
	assert_eq(DamageCalculator.calculate(-5, 100, 0), 0)
	assert_eq(DamageCalculator.calculate(100, -10, 0), 0)
	assert_eq(DamageCalculator.calculate(100, 100, 0, -2.0, 1.0), 0)


func test_negative_defense_is_treated_as_zero() -> void:
	assert_eq(DamageCalculator.calculate(100, 100, -50), 100)


func test_giap_multiplier_is_linear_and_capped_at_three_stacks() -> void:
	assert_almost_eq(DamageCalculator.giap_multiplier(0), 1.0, 0.0001)
	assert_almost_eq(DamageCalculator.giap_multiplier(1), 0.9, 0.0001)
	assert_almost_eq(DamageCalculator.giap_multiplier(3), 0.7, 0.0001)
	assert_almost_eq(DamageCalculator.giap_multiplier(5), 0.7, 0.0001)
	assert_almost_eq(DamageCalculator.giap_multiplier(-1), 1.0, 0.0001)


func test_giap_reduces_damage_through_status_term() -> void:
	# 100 × 0.7 = 70; không có FLOAT_EPSILON thì kết quả có thể thành 69.
	var damage := DamageCalculator.calculate(100, 100, 0, 1.0, DamageCalculator.giap_multiplier(3))
	assert_eq(damage, 70)
