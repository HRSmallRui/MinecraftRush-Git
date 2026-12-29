extends SkillButton

@export var skill_area_scene: PackedScene
@export var duration_list: Array[FloatSaver]
@export var skill_damage_list: Array[DamageBlock]
@export var slow_buff_scene: PackedScene
@export var freeze_buff_scene: PackedScene

var skill_level: int

func _ready() -> void:
	super()
	skill_level = Stage.instance.get_hero_skill_level(12)
	pass


func skill_unlease():
	super()
	var summon_pos: Vector2 = Stage.instance.get_local_mouse_position()
	var skill_area: SkillConditionArea2D = skill_area_scene.instantiate()
	skill_area.skill_level = skill_level
	skill_area.position = summon_pos
	Stage.instance.bullets.add_child(skill_area)
	pass
