class_name ClashSystem
extends RefCounted
## Giải quyết Clash theo luật P0 (decisions.md mục 4 và 5).
## Quy trình: so Clash Power → hòa thì tung lại một lần (tỉ lệ theo cấp độ)
## → vẫn hòa thì break coin (mỗi bên -2 Sanity mỗi Coin), tung lại, tối đa 10 lần
## → vẫn hòa thì so Clash Power lần cuối; bằng nhau thì cả hai cùng thực hiện.
## Không dùng quy tắc "bên phòng thủ thắng" và không hủy Clash khi hòa.

const MAX_BREAK_COINS := 10
const BREAK_SANITY_PER_COIN := 2
const REFLIP_BASE_CHANCE := 50
const REFLIP_LEVEL_BONUS_MAX := 10


## Tỉ lệ ngửa của lần tung lại: 50 + cấp độ (tối đa +10), kẹp 5–95%.
static func reflip_chance(level: int) -> int:
	var clamped_level := clampi(level, ClashSide.LEVEL_MIN, ClashSide.LEVEL_MAX)
	var bonus := mini(clamped_level, REFLIP_LEVEL_BONUS_MAX)
	return clampi(REFLIP_BASE_CHANCE + bonus, CoinSystem.HEADS_CHANCE_MIN, CoinSystem.HEADS_CHANCE_MAX)


## Không sửa attacker hay defender. Sanity sau break coin nằm trong ClashResult.
static func resolve(attacker: ClashSide, defender: ClashSide, rng: RandomNumberGenerator) -> ClashResult:
	assert(attacker != null and defender != null and rng != null, "Clash cần đủ hai bên và RNG")

	var result := ClashResult.new()
	var attacker_sanity := attacker.sanity
	var defender_sanity := defender.sanity

	var attacker_power := _roll_power(attacker, rng, attacker_sanity)
	var defender_power := _roll_power(defender, rng, defender_sanity)

	if attacker_power == defender_power:
		result.reflip_used = true
		attacker_power = _roll_power_with_chance(attacker, rng, reflip_chance(attacker.level))
		defender_power = _roll_power_with_chance(defender, rng, reflip_chance(defender.level))

	while attacker_power == defender_power and result.break_count < MAX_BREAK_COINS:
		result.break_count += 1
		attacker_sanity = _apply_break(attacker_sanity, attacker.coin_count)
		defender_sanity = _apply_break(defender_sanity, defender.coin_count)
		attacker_power = _roll_power(attacker, rng, attacker_sanity)
		defender_power = _roll_power(defender, rng, defender_sanity)

	result.attacker_power = attacker_power
	result.defender_power = defender_power
	result.attacker_sanity = attacker_sanity
	result.defender_sanity = defender_sanity
	result.winner = _decide_winner(attacker_power, defender_power)
	return result


static func _apply_break(sanity: int, coin_count: int) -> int:
	return clampi(sanity - BREAK_SANITY_PER_COIN * coin_count, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)


static func _roll_power(side: ClashSide, rng: RandomNumberGenerator, sanity: int) -> int:
	var results := CoinSystem.roll_coins(rng, sanity, side.coin_count)
	return _power_from_results(side, results)


static func _roll_power_with_chance(side: ClashSide, rng: RandomNumberGenerator, chance: int) -> int:
	var results := CoinSystem.roll_coins_with_chance(rng, chance, side.coin_count)
	return _power_from_results(side, results)


static func _power_from_results(side: ClashSide, results: Array[bool]) -> int:
	return CoinSystem.skill_power(side.base_clash, side.coin_bonus, results) + side.modifier


static func _decide_winner(attacker_power: int, defender_power: int) -> ClashResult.Winner:
	if attacker_power > defender_power:
		return ClashResult.Winner.ATTACKER
	if defender_power > attacker_power:
		return ClashResult.Winner.DEFENDER
	return ClashResult.Winner.BOTH
