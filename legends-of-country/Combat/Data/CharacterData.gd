class_name CharacterData
extends Resource
## Dữ liệu tĩnh của nhân vật hoặc kẻ địch (Resource .tres). Dùng chung cho cả hai bên.
## Mỗi nhân vật có 1 hoặc 2 nguyên tố (mục 9.4 GDD).

const ELEMENT_COUNT_MIN := 1
const ELEMENT_COUNT_MAX := 2

@export var display_name: String = ""
@export var elements: Array[int] = []
@export var max_hp: int = 100
@export var attack: int = 100
@export var defense: int = 0
@export var base_speed: int = 5
@export var max_stagger: int = 30
@export var sanity: int = 0
@export var level: int = 1
@export var skills: Array[SkillData] = []


func is_valid() -> bool:
	if elements.size() < ELEMENT_COUNT_MIN or elements.size() > ELEMENT_COUNT_MAX:
		return false
	for element in elements:
		if not ElementSystem.is_valid(element):
			return false
	for skill in skills:
		if skill == null or not skill.is_valid():
			return false
	return max_hp > 0 and max_stagger > 0
