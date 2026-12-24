class_name ClashResult
extends RefCounted
## Kết quả một lần Clash, gồm trạng thái Sanity sau break coin.

enum Winner { ATTACKER, DEFENDER, BOTH }

var winner: Winner = Winner.BOTH
var attacker_power: int = 0
var defender_power: int = 0
var break_count: int = 0
var attacker_sanity: int = 0
var defender_sanity: int = 0
var reflip_used: bool = false
