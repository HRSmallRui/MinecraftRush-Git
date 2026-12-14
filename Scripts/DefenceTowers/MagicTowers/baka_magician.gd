extends Magician

@export var summon_marker_pos_list: Array[Node2D]


func _ready() -> void:
	super()
	tower.start_data.damage_low = 9
	tower.start_data.damage_high = 9
	tower.update_tower_damage()
	pass


func frame_condition():
	if animation == "shoot_front" or animation == "shoot_back":
		if frame == summon_frame:
			var target_list: Array[Enemy]
			for body in tower.tower_area.get_overlapping_bodies():
				var enemy: Enemy = body.owner
				target_list.append(enemy)
			if target_list.is_empty(): return
			AudioManager.instance.magic_shot_audio.play()
			for summon_marker in summon_marker_pos_list:
				var target_enemy: Enemy = target_list.pick_random()
				var magic_ball: Bullet = magic_bullet_scene.instantiate()
				magic_ball.position = summon_marker.global_position
				magic_ball.target_position = target_enemy.hurt_box.global_position
				magic_ball.damage = randi_range(tower.current_data.damage_low,tower.current_data.damage_high)
				magic_ball.move_type = Bullet.MoveType.CurveLeft if randf() < 0.5 else Bullet.MoveType.CurveRight
				Stage.instance.bullets.add_child(magic_ball)
	pass


func anim_offset():
	for target in summon_marker_pos_list:
		target.global_rotation = 0
	pass
