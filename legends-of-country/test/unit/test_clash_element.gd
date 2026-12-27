extends GutTest


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return rng


func test_he_so_nguyen_to_lon_hon_1_lam_tang_clash_power() -> void:
	var attacker := ClashSide.new(10, 0, 1, 0, 0, 0, 1.2)
	var defender := ClashSide.new(10, 0, 1, 0, 0, 0, 1.0)
	var result := ClashSystem.resolve(attacker, defender, _rng())
	assert_eq(result.attacker_power, 12)
	assert_eq(result.defender_power, 10)
	assert_eq(result.winner, ClashResult.Winner.ATTACKER)


func test_he_so_nguyen_to_nho_hon_1_lam_giam_clash_power() -> void:
	var attacker := ClashSide.new(10, 0, 1, 0, 0, 0, 0.8)
	var defender := ClashSide.new(10, 0, 1, 0, 0, 0, 1.0)
	var result := ClashSystem.resolve(attacker, defender, _rng())
	assert_eq(result.attacker_power, 8)
	assert_eq(result.winner, ClashResult.Winner.DEFENDER)


func test_lam_tron_xuong_sau_khi_nhan() -> void:
	var attacker := ClashSide.new(7, 0, 1, 0, 0, 0, 0.5)
	var defender := ClashSide.new(0, 0, 1, 0, 0, 0, 1.0)
	var result := ClashSystem.resolve(attacker, defender, _rng())
	assert_eq(result.attacker_power, 3)


func test_mac_dinh_he_so_1_khong_doi_clash_power() -> void:
	var side := ClashSide.new(10)
	assert_eq(side.element_multiplier, 1.0)
	var result := ClashSystem.resolve(side, ClashSide.new(4), _rng())
	assert_eq(result.attacker_power, 10)


func test_he_so_am_bi_kep_ve_0() -> void:
	var side := ClashSide.new(10, 0, 1, 0, 0, 0, -1.0)
	assert_eq(side.element_multiplier, 0.0)
	var result := ClashSystem.resolve(side, ClashSide.new(4), _rng())
	assert_eq(result.attacker_power, 0)
