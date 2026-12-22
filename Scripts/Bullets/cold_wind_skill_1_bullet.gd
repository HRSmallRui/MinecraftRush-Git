extends ShooterBullet

@export var skill_area_scene: PackedScene


func _on_move_finshed() -> void:
	var skill_area: SkillConditionArea2D = skill_area_scene.instantiate()
	skill_area.skill_level = special_skill_level
	skill_area.position = global_position
	Stage.instance.bullets.add_child(skill_area)
	queue_free()
	pass # Replace with function body.
