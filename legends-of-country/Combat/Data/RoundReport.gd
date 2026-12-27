class_name RoundReport
extends RefCounted
## Kết quả một lượt: các pha Clash, các đòn đã trúng và trạng thái kết thúc trận.

var clash_results: Array[ClashResult] = []
## Mỗi phần tử: {attacker: String, target: String, skill: String, damage: int}.
var hits: Array[Dictionary] = []
var finished: bool = false
## "players", "enemies", hoặc "" khi trận chưa kết thúc.
var winner: String = ""
