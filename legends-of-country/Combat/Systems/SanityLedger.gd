class_name SanityLedger
extends RefCounted
## Sanity của một nhân vật trong một vòng.
## Trong vòng, mọi thay đổi (break coin, sự kiện) áp dụng ngay để ảnh hưởng tỉ lệ tung Coin.
## Giới hạn ±10 chỉ áp dụng MỘT LẦN khi hết vòng (end_round): tổng thay đổi của vòng bị kẹp ±10.
## Sanity luôn kẹp ở -45..45 và mọi thay đổi được ghi vào nhật ký.

const ROUND_CAP := 10

var sanity: int
var round_start: int
var history: Array[SanityChange] = []


func _init(p_sanity: int = 0) -> void:
	sanity = clampi(p_sanity, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
	round_start = sanity


## Áp dụng ngay trong vòng, chỉ kẹp ở -45..45. Trả về lượng thay đổi thực tế.
func apply(amount: int, source: SanityChange.Source) -> int:
	var new_sanity := clampi(sanity + amount, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
	var applied := new_sanity - sanity
	sanity = new_sanity
	history.append(SanityChange.new(source, amount, applied))
	return applied


## Kẹp tổng thay đổi của vòng ở ±10 rồi bắt đầu vòng mới. Trả về phần bị cắt (0 nếu không cắt).
func end_round() -> int:
	var net := sanity - round_start
	var capped_net := clampi(net, -ROUND_CAP, ROUND_CAP)
	var trimmed := capped_net - net
	if trimmed != 0:
		sanity = clampi(round_start + capped_net, CoinSystem.SANITY_MIN, CoinSystem.SANITY_MAX)
		history.append(SanityChange.new(SanityChange.Source.ROUND_CAP, -net, trimmed))
	round_start = sanity
	return trimmed
