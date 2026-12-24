class_name CoinSystem
extends RefCounted
## Tung Coin và tính Skill Power theo GDD mục 4.
## Logic thuần: không phụ thuộc Node/scene, nên test được headless bằng GUT.
## RNG được truyền từ ngoài vào để kết quả tái lập được khi dùng cùng seed.

const SANITY_MIN := -45
const SANITY_MAX := 45
const HEADS_CHANCE_MIN := 5
const HEADS_CHANCE_MAX := 95
const COIN_COUNT_MIN := 1
const COIN_COUNT_MAX := 4


## Tỉ lệ Heads (đơn vị %) theo Sanity: Clamp(50 + Sanity, 5, 95).
## Sanity được kẹp về khoảng -45..45 trước khi tính.
static func heads_chance(sanity: int) -> int:
	var clamped_sanity := clampi(sanity, SANITY_MIN, SANITY_MAX)
	return clampi(50 + clamped_sanity, HEADS_CHANCE_MIN, HEADS_CHANCE_MAX)


## Tung một Coin. Trả về true nếu Heads (thành công).
static func flip(rng: RandomNumberGenerator, sanity: int) -> bool:
	return rng.randf() * 100.0 < heads_chance(sanity)


## Tung nhiều Coin cho một chiêu. Số Coin được kẹp về 1..4 theo GDD mục 13.1.
static func roll_coins(rng: RandomNumberGenerator, sanity: int, coin_count: int) -> Array[bool]:
	var count := clampi(coin_count, COIN_COUNT_MIN, COIN_COUNT_MAX)
	var results: Array[bool] = []
	for i in count:
		results.append(flip(rng, sanity))
	return results


## SkillPower = BasePower + tổng CoinPower của các Coin thành công (GDD mục 4.1).
static func skill_power(base_power: int, coin_power: int, results: Array[bool]) -> int:
	var success_count := 0
	for result in results:
		if result:
			success_count += 1
	return base_power + coin_power * success_count
