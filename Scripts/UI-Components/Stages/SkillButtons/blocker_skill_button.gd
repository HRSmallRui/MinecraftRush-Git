extends SkillButton

@export var blocker_area_scene: PackedScene

var skill_level: int


func _ready() -> void:
	super()
	skill_level = Stage.instance.get_hero_skill_level(13)
	pass


func skill_unlease():
	super()
	Stage.instance.hero_list[0].call_deferred("recover_all_colddown_times")
	var skill_area: SkillConditionArea2D = blocker_area_scene.instantiate()
	skill_area.skill_level = skill_level
	skill_area.position = Stage.instance.get_local_mouse_position()
	Stage.instance.bullets.add_child(skill_area)
	pass
