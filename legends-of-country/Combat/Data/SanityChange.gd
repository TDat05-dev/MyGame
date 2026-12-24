class_name SanityChange
extends RefCounted
## Một lần thay đổi Sanity: giá trị yêu cầu và giá trị thực tế sau giới hạn.

enum Source { BREAK_COIN, EVENT, ROUND_CAP }

var source: Source
var requested: int
var applied: int


func _init(p_source: Source = Source.EVENT, p_requested: int = 0, p_applied: int = 0) -> void:
	source = p_source
	requested = p_requested
	applied = p_applied
