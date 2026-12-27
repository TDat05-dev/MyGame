class_name BattleUnit
extends RefCounted
## Trạng thái runtime của một đơn vị trong trận, tách khỏi CharacterData (dữ liệu tĩnh).
## Combatant giữ Speed và cờ Stagger để TurnSystem dùng trực tiếp.

var data: CharacterData
var is_enemy: bool
var combatant: Combatant
var hp: int
var stagger_gauge: int
var giap: GiapState
var ledger: SanityLedger
var level: int


func _init(p_data: CharacterData, p_is_enemy: bool = false) -> void:
	assert(p_data != null, "BattleUnit cần CharacterData")
	data = p_data
	is_enemy = p_is_enemy
	combatant = Combatant.new(p_data.display_name, p_data.base_speed, 0)
	hp = p_data.max_hp
	stagger_gauge = p_data.max_stagger
	giap = GiapState.new()
	ledger = SanityLedger.new(p_data.sanity)
	level = p_data.level


func is_alive() -> bool:
	return hp > 0
