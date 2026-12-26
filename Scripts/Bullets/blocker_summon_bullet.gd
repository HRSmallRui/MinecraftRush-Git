extends ShooterBullet

@export var tnt_runner_scene: PackedScene


func _ready() -> void:
	super()
	await get_tree().create_timer(0.4,false).timeout
	var tnt_runner: SkillConditionArea2D = tnt_runner_scene.instantiate()
	tnt_runner.skill_level = special_skill_level
	tnt_runner.position = global_position
	Stage.instance.bullets.add_child(tnt_runner)
	queue_free()
	pass
