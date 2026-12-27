class_name ClashSystem
extends RefCounted
## Giải quyết Clash theo luật P0 (decisions.md mục 4 và 5).
## Quy trình: so Clash Power → hòa thì tung lại một lần (tỉ lệ theo cấp độ)
## → vẫn hòa thì break coin (mỗi bên -2 Sanity mỗi Coin), tung lại, tối đa 10 lần
## → vẫn hòa thì so Clash Power lần cuối; bằng nhau thì cả hai cùng thực hiện.
## Không dùng quy tắc "bên phòng thủ thắng" và không hủy Clash khi hòa.
## Break coin đổi Sanity ngay để ảnh hưởng tỉ lệ tung. Giới hạn ±10 chỉ áp khi hết vòng.
## Nếu không truyền ledger, hàm tự tạo ledger và kết thúc vòng trước khi trả kết quả.
## Clash Power = (BaseClash + CoinBonus + Modifier) × element_multiplier, làm tròn xuống.

const MAX_BREAK_COINS := 10
const BREAK_SANITY_PER_COIN := 2
const REFLIP_BASE_CHANCE := 50
const REFLIP_LEVEL_BONUS_MAX := 10


## Tỉ lệ ngửa của lần tung lại: 50 + cấp độ (tối đa +10), kẹp 5–95%.
static func reflip_chance(level: int) -> int:
	var clamped_level := clampi(level, ClashSide.LEVEL_MIN, ClashSide.LEVEL_MAX)
	var bonus := mini(clamped_level, REFLIP_LEVEL_BONUS_MAX)
	return clampi(REFLIP_BASE_CHANCE + bonus, CoinSystem.HEADS_CHANCE_MIN, CoinSystem.HEADS_CHANCE_MAX)


## Không sửa attacker hay defender. Nếu ledger được truyền vào, caller chịu trách nhiệm gọi end_round().
static func resolve(
		attacker: ClashSide,
		defender: ClashSide,
		rng: RandomNumberGenerator,
		attacker_ledger: SanityLedger = null,
		defender_ledger: SanityLedger = null) -> ClashResult:
	assert(attacker != null and defender != null and rng != null, "Clash cần đủ hai bên và RNG")

	var owns_attacker_ledger := attacker_ledger == null
	var owns_defender_ledger := defender_ledger == null
	var a_ledger := attacker_ledger if attacker_ledger != null else SanityLedger.new(attacker.sanity)
	var d_ledger := defender_ledger if defender_ledger != null else SanityLedger.new(defender.sanity)

	var result := ClashResult.new()
	var attacker_power := _roll_power(attacker, rng, a_ledger.sanity)
	var defender_power := _roll_power(defender, rng, d_ledger.sanity)

	if attacker_power == defender_power:
		result.reflip_used = true
		attacker_power = _roll_power_with_chance(attacker, rng, reflip_chance(attacker.level))
		defender_power = _roll_power_with_chance(defender, rng, reflip_chance(defender.level))

	while attacker_power == defender_power and result.break_count < MAX_BREAK_COINS:
		result.break_count += 1
		a_ledger.apply(-BREAK_SANITY_PER_COIN * attacker.coin_count, SanityChange.Source.BREAK_COIN)
		d_ledger.apply(-BREAK_SANITY_PER_COIN * defender.coin_count, SanityChange.Source.BREAK_COIN)
		attacker_power = _roll_power(attacker, rng, a_ledger.sanity)
		defender_power = _roll_power(defender, rng, d_ledger.sanity)

	if owns_attacker_ledger:
		a_ledger.end_round()
	if owns_defender_ledger:
		d_ledger.end_round()

	result.attacker_power = attacker_power
	result.defender_power = defender_power
	result.attacker_sanity = a_ledger.sanity
	result.defender_sanity = d_ledger.sanity
	result.winner = _decide_winner(attacker_power, defender_power)
	return result


static func _roll_power(side: ClashSide, rng: RandomNumberGenerator, sanity: int) -> int:
	var results := CoinSystem.roll_coins(rng, sanity, side.coin_count)
	return _power_from_results(side, results)


static func _roll_power_with_chance(side: ClashSide, rng: RandomNumberGenerator, chance: int) -> int:
	var results := CoinSystem.roll_coins_with_chance(rng, chance, side.coin_count)
	return _power_from_results(side, results)


## Cộng Coin và Modifier trước, rồi nhân hệ số nguyên tố và làm tròn xuống.
static func _power_from_results(side: ClashSide, results: Array[bool]) -> int:
	var raw := CoinSystem.skill_power(side.base_clash, side.coin_bonus, results) + side.modifier
	return floori(float(raw) * side.element_multiplier + DamageCalculator.FLOAT_EPSILON)


static func _decide_winner(attacker_power: int, defender_power: int) -> ClashResult.Winner:
	if attacker_power > defender_power:
		return ClashResult.Winner.ATTACKER
	if defender_power > attacker_power:
		return ClashResult.Winner.DEFENDER
	return ClashResult.Winner.BOTH
