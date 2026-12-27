extends GutTest

const ElementSystem := preload("res://Combat/Systems/ElementSystem.gd")
const E := ElementSystem.Element


func test_kim_khac_moc_la_strong() -> void:
	assert_eq(ElementSystem.relation_multiplier(E.KIM, E.MOC), ElementSystem.STRONG_MULTIPLIER)


func test_moc_bi_kim_khac_la_weak() -> void:
	assert_eq(ElementSystem.relation_multiplier(E.MOC, E.KIM), ElementSystem.WEAK_MULTIPLIER)


func test_vong_ngu_hanh_day_du() -> void:
	var cycle := [[E.KIM, E.MOC], [E.MOC, E.THO], [E.THO, E.THUY], [E.THUY, E.HOA], [E.HOA, E.KIM]]
	for pair in cycle:
		assert_eq(ElementSystem.relation_multiplier(pair[0], pair[1]), ElementSystem.STRONG_MULTIPLIER)
		assert_eq(ElementSystem.relation_multiplier(pair[1], pair[0]), ElementSystem.WEAK_MULTIPLIER)


func test_nguyen_to_khong_tuong_khac_la_neutral() -> void:
	assert_eq(ElementSystem.relation_multiplier(E.KIM, E.THUY), ElementSystem.NEUTRAL_MULTIPLIER)
	assert_eq(ElementSystem.relation_multiplier(E.THUY, E.KIM), ElementSystem.NEUTRAL_MULTIPLIER)


func test_cung_nguyen_to_la_neutral() -> void:
	assert_eq(ElementSystem.relation_multiplier(E.HOA, E.HOA), ElementSystem.NEUTRAL_MULTIPLIER)


func test_bong_toi_va_anh_sang_khac_nhau_hai_chieu() -> void:
	assert_eq(ElementSystem.relation_multiplier(E.BONG_TOI, E.ANH_SANG), ElementSystem.STRONG_MULTIPLIER)
	assert_eq(ElementSystem.relation_multiplier(E.ANH_SANG, E.BONG_TOI), ElementSystem.STRONG_MULTIPLIER)


func test_linh_hon_luon_trung_tinh() -> void:
	for element in [E.KIM, E.MOC, E.THUY, E.HOA, E.THO, E.BONG_TOI, E.ANH_SANG]:
		assert_eq(ElementSystem.relation_multiplier(E.LINH_HON, element), ElementSystem.NEUTRAL_MULTIPLIER)
		assert_eq(ElementSystem.relation_multiplier(element, E.LINH_HON), ElementSystem.NEUTRAL_MULTIPLIER)


func test_nguyen_to_khong_hop_le_tra_neutral() -> void:
	assert_eq(ElementSystem.relation_multiplier(99, E.KIM), ElementSystem.NEUTRAL_MULTIPLIER)
	assert_eq(ElementSystem.relation_multiplier(E.KIM, -1), ElementSystem.NEUTRAL_MULTIPLIER)


func test_best_multiplier_lay_cap_cao_nhat() -> void:
	# Kim đánh [Mộc, Hỏa]: Mộc = 1.2, Hỏa = 0.8, lấy 1.2.
	assert_eq(ElementSystem.best_multiplier(E.KIM, [E.MOC, E.HOA]), ElementSystem.STRONG_MULTIPLIER)


func test_best_multiplier_bo_qua_nguyen_to_khong_hop_le() -> void:
	assert_eq(ElementSystem.best_multiplier(E.KIM, [99, E.HOA]), ElementSystem.WEAK_MULTIPLIER)


func test_best_multiplier_danh_sach_rong_tra_neutral() -> void:
	assert_eq(ElementSystem.best_multiplier(E.KIM, []), ElementSystem.NEUTRAL_MULTIPLIER)


func test_muc_tieu_stagger_lay_cap_cao_nhat() -> void:
	# Kim đánh [Hỏa, Thủy] khi Stagger: Hỏa = 0.8, Thủy = 1.0, lấy 1.0.
	var value := ElementSystem.damage_multiplier(E.KIM, [E.HOA, E.THUY], true)
	assert_eq(value, ElementSystem.NEUTRAL_MULTIPLIER)


func test_khong_stagger_co_skill_doi_dau_so_voi_skill_doi_dau() -> void:
	# Kim đánh [Hỏa]; skill đối đầu là Mộc. Phải dùng Mộc (1.2), không dùng Hỏa (0.8).
	var value := ElementSystem.damage_multiplier(E.KIM, [E.HOA], false, E.MOC)
	assert_eq(value, ElementSystem.STRONG_MULTIPLIER)


func test_khong_stagger_khong_co_skill_doi_dau_lay_cap_cao_nhat() -> void:
	var value := ElementSystem.damage_multiplier(E.KIM, [E.MOC, E.HOA], false)
	assert_eq(value, ElementSystem.STRONG_MULTIPLIER)


func test_khong_co_muc_tieu_tra_neutral() -> void:
	assert_eq(ElementSystem.damage_multiplier(E.KIM, [], false), ElementSystem.NEUTRAL_MULTIPLIER)
