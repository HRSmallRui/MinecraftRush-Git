extends Resource
class_name HeroSavBlock

@export var hero_level: int = 1
@export var hero_exp: int = 0
@export var unlocked: bool = false
@export var skill_levels: Array[int] = [0,0,0,0,0]
@export var current_skill_point: int


func _init(level: int = 1,current_skill_points: int = 0,unlocked: bool = false,skill_levels: Array[int] = [0,0,0,0,0],exp: int = 0) -> void:
	hero_level = level
	current_skill_point = current_skill_points
	unlocked = unlocked
	skill_levels = skill_levels
	self.hero_exp = exp
	pass
