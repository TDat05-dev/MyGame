class_name ElementSystem
extends RefCounted

## Hệ thống nguyên tố: tính hệ số tương khắc giữa nguyên tố của skill và nguyên tố của mục tiêu.
## Quy tắc theo mục 9.4 GDD:
## - Mỗi skill có đúng 1 nguyên tố. Mỗi nhân vật/kẻ địch có 1 hoặc 2 nguyên tố.
## - Clash: dùng relation_multiplier() giữa nguyên tố skill và nguyên tố skill đối đầu.
## - Sát thương: damage_multiplier() chọn quy tắc theo trạng thái Stagger và skill đối đầu.

enum Element { KIM, MOC, THUY, HOA, THO, BONG_TOI, ANH_SANG, LINH_HON }

const STRONG_MULTIPLIER := 1.2
const WEAK_MULTIPLIER := 0.8
const NEUTRAL_MULTIPLIER := 1.0

## Nguyên tố key khắc nguyên tố value. Bóng tối và Ánh sáng khắc nhau hai chiều.
## Linh hồn không có trong bảng nên trung tính với mọi nguyên tố.
const BEATS := {
	Element.KIM: Element.MOC,
	Element.MOC: Element.THO,
	Element.THO: Element.THUY,
	Element.THUY: Element.HOA,
	Element.HOA: Element.KIM,
	Element.BONG_TOI: Element.ANH_SANG,
	Element.ANH_SANG: Element.BONG_TOI,
}


static func is_valid(element: int) -> bool:
	return element >= Element.KIM and element <= Element.LINH_HON


## Hệ số khi nguyên tố tấn công đánh nguyên tố phòng thủ.
## Trả về STRONG nếu tấn công khắc phòng thủ, WEAK nếu bị khắc, NEUTRAL cho các trường hợp còn lại.
static func relation_multiplier(attacker: int, defender: int) -> float:
	if not is_valid(attacker) or not is_valid(defender):
		return NEUTRAL_MULTIPLIER
	if attacker == Element.LINH_HON or defender == Element.LINH_HON:
		return NEUTRAL_MULTIPLIER
	if BEATS.get(attacker, -1) == defender:
		return STRONG_MULTIPLIER
	if BEATS.get(defender, -1) == attacker:
		return WEAK_MULTIPLIER
	return NEUTRAL_MULTIPLIER


## Hệ số sát thương của một skill theo mục 9.4:
## - Mục tiêu đang Stagger: lấy cặp (nguyên tố skill, nguyên tố mục tiêu) có hệ số cao nhất.
## - Không Stagger và có skill đối đầu: so nguyên tố skill với nguyên tố skill đối đầu.
## - Không Stagger và không có skill đối đầu: lấy cặp có hệ số cao nhất.
## counter_element < 0 nghĩa là không có skill đối đầu.
static func damage_multiplier(
		skill_element: int,
		target_elements: Array,
		is_staggered: bool,
		counter_element: int = -1) -> float:
	if not is_staggered and counter_element >= 0:
		return relation_multiplier(skill_element, counter_element)
	return best_multiplier(skill_element, target_elements)


## Hệ số cao nhất trong các cặp (nguyên tố skill, nguyên tố mục tiêu).
## Danh sách rỗng hoặc chứa nguyên tố không hợp lệ được bỏ qua; nếu không còn cặp hợp lệ thì trả NEUTRAL.
static func best_multiplier(skill_element: int, target_elements: Array) -> float:
	var best := -1.0
	for target_element in target_elements:
		if not is_valid(target_element):
			continue
		var value := relation_multiplier(skill_element, target_element)
		if value > best:
			best = value
	if best < 0.0:
		return NEUTRAL_MULTIPLIER
	return best
