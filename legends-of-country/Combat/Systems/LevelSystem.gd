class_name LevelSystem
extends RefCounted
## Cấp độ tướng: thưởng EXP và tiền sau trận, nâng cấp tốn EXP và tiền (decisions.md mục 2).
## Các con số dưới đây là PLACEHOLDER để test. GDD chưa chốt lượng EXP, tiền và chi phí nâng cấp.
## Đổi con số ở đây, không cần sửa logic.

const MIN_LEVEL := 1
const MAX_LEVEL := ClashSide.LEVEL_MAX

# PLACEHOLDER: chi phí nâng cấp từ cấp L lên L+1 = L × hệ số.
const UPGRADE_EXP_PER_LEVEL := 100
const UPGRADE_GOLD_PER_LEVEL := 50

# PLACEHOLDER: thưởng khi thắng quái thường. Boss nhân với BOSS_REWARD_MULTIPLIER. Thua không có thưởng.
const WIN_EXP := 50
const WIN_GOLD := 30
const BOSS_REWARD_MULTIPLIER := 3


static func upgrade_exp_cost(level: int) -> int:
	return clampi(level, MIN_LEVEL, MAX_LEVEL) * UPGRADE_EXP_PER_LEVEL


static func upgrade_gold_cost(level: int) -> int:
	return clampi(level, MIN_LEVEL, MAX_LEVEL) * UPGRADE_GOLD_PER_LEVEL


static func exp_reward(won: bool, is_boss: bool) -> int:
	if not won:
		return 0
	return WIN_EXP * (BOSS_REWARD_MULTIPLIER if is_boss else 1)


static func gold_reward(won: bool, is_boss: bool) -> int:
	if not won:
		return 0
	return WIN_GOLD * (BOSS_REWARD_MULTIPLIER if is_boss else 1)


## Cộng EXP và tiền sau trận. Thua không có thưởng.
static func apply_battle_result(progress: CharacterProgress, won: bool, is_boss: bool) -> void:
	progress.exp_points += exp_reward(won, is_boss)
	progress.gold += gold_reward(won, is_boss)


static func can_upgrade(progress: CharacterProgress) -> bool:
	if progress.level >= MAX_LEVEL:
		return false
	var enough_exp := progress.exp_points >= upgrade_exp_cost(progress.level)
	var enough_gold := progress.gold >= upgrade_gold_cost(progress.level)
	return enough_exp and enough_gold


## Nâng cấp nếu đủ tài nguyên. Trả về false và giữ nguyên trạng thái nếu không đủ.
static func upgrade(progress: CharacterProgress) -> bool:
	if not can_upgrade(progress):
		return false
	progress.exp_points -= upgrade_exp_cost(progress.level)
	progress.gold -= upgrade_gold_cost(progress.level)
	progress.level += 1
	return true
