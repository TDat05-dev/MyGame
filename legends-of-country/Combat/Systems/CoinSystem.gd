class_name CoinSystem
extends RefCounted
## Tung Coin và tính Skill Power. Thuần logic, không phụ thuộc Scene.

const SANITY_MIN := -45
const SANITY_MAX := 45
const HEADS_CHANCE_MIN := 5
const HEADS_CHANCE_MAX := 95
const COIN_COUNT_MIN := 1
const COIN_COUNT_MAX := 4


## P(Heads) = Clamp(50 + Sanity, 5, 95) theo GDD mục 4.2.
static func heads_chance(sanity: int) -> int:
	var clamped_sanity := clampi(sanity, SANITY_MIN, SANITY_MAX)
	return clampi(50 + clamped_sanity, HEADS_CHANCE_MIN, HEADS_CHANCE_MAX)


static func flip(rng: RandomNumberGenerator, sanity: int) -> bool:
	return flip_with_chance(rng, heads_chance(sanity))


## Tung một Coin với xác suất ngửa cho trước (dùng cho lần tung lại theo cấp độ).
static func flip_with_chance(rng: RandomNumberGenerator, chance: int) -> bool:
	var clamped_chance := clampi(chance, HEADS_CHANCE_MIN, HEADS_CHANCE_MAX)
	return rng.randf() * 100.0 < clamped_chance


static func roll_coins(rng: RandomNumberGenerator, sanity: int, coin_count: int) -> Array[bool]:
	return roll_coins_with_chance(rng, heads_chance(sanity), coin_count)


static func roll_coins_with_chance(rng: RandomNumberGenerator, chance: int, coin_count: int) -> Array[bool]:
	var count := clampi(coin_count, COIN_COUNT_MIN, COIN_COUNT_MAX)
	var results: Array[bool] = []
	for i in count:
		results.append(flip_with_chance(rng, chance))
	return results


static func skill_power(base_power: int, coin_power: int, results: Array[bool]) -> int:
	var success_count := 0
	for result in results:
		if result:
			success_count += 1
	return base_power + coin_power * success_count
