extends GutTest

const CHARACTER_PATHS := [
	"res://Combat/Data/Characters/tran_hung_dao.tres",
	"res://Combat/Data/Characters/hai_ba_trung.tres",
	"res://Combat/Data/Characters/quang_trung.tres",
]
const ENEMY_PATHS := [
	"res://Combat/Data/Enemies/hac_tuong.tres",
]
const SKILL_PATHS := [
	"res://Combat/Data/Skills/thu_the.tres",
	"res://Combat/Data/Skills/hich_tuong_si.tres",
	"res://Combat/Data/Skills/bach_dang_tran.tres",
	"res://Combat/Data/Skills/khoi_nghia.tres",
	"res://Combat/Data/Skills/me_linh_danh_up.tres",
	"res://Combat/Data/Skills/lua_nghia_binh.tres",
	"res://Combat/Data/Skills/than_toc.tres",
	"res://Combat/Data/Skills/tien_danh_thang_long.tres",
	"res://Combat/Data/Skills/tap_kich.tres",
	"res://Combat/Data/Skills/hac_tram.tres",
	"res://Combat/Data/Skills/hon_hoa.tres",
	"res://Combat/Data/Skills/cuong_no.tres",
]


func test_moi_skill_load_va_hop_le() -> void:
	for path in SKILL_PATHS:
		var skill := load(path) as SkillData
		assert_not_null(skill, path)
		if skill != null:
			assert_true(skill.is_valid(), path)


func test_moi_nhan_vat_co_3_ky_nang_hop_le() -> void:
	for path in CHARACTER_PATHS:
		_assert_character_valid(path)


func test_ke_dich_hop_le() -> void:
	for path in ENEMY_PATHS:
		_assert_character_valid(path)


func test_bang_du_lieu_chay_duoc_tran_dau() -> void:
	var players: Array[BattleUnit] = []
	for path in CHARACTER_PATHS:
		players.append(BattleUnit.new(load(path) as CharacterData, false))
	var enemies: Array[BattleUnit] = []
	for path in ENEMY_PATHS:
		enemies.append(BattleUnit.new(load(path) as CharacterData, true))

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var controller := BattleController.new(players, enemies, rng)
	var actions: Array[Dictionary] = []
	for player in players:
		actions.append({"unit": player, "skill_index": 0, "target": enemies[0]})
	var report := controller.play_round(actions)
	assert_gt(report.hits.size() + report.clash_results.size(), 0, "Lượt đầu phải có ít nhất một hành động")


func _assert_character_valid(path: String) -> void:
	var data := load(path) as CharacterData
	assert_not_null(data, path)
	if data == null:
		return
	assert_true(data.is_valid(), path)
	assert_eq(data.skills.size(), 3, path)
