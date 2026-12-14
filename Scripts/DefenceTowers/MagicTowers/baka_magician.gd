extends Magician

@export var summon_marker_pos_list: Array[Node2D]
@export var baka_buff_scene: PackedScene
@export var baka_buff_duration_list: Array[float]

@onready var baka_audio: AudioStreamPlayer = $BakaAudio
@onready var boom_audio: AudioStreamPlayer = $BoomAudio
@onready var skill_1_timer: Timer = $Skill1Timer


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


func shoot():
	if tower.tower_skill_levels[0] > 0 and skill_1_timer.is_stopped():
		for body in tower.tower_area.get_overlapping_bodies():
			var enemy: Enemy = body.owner
			var group = enemy.get_groups()
			if group.has("boss") or group.has("super_unit") or group.has("god"): continue
			play("curse")
			AudioManager.instance.magic_shoot_heavy_audio.play()
			var baka_buff: PropertyBuff = baka_buff_scene.instantiate()
			baka_buff.duration = baka_buff_duration_list[tower.tower_skill_levels[0]-1]
			enemy.buffs.add_child(baka_buff)
			skill_1_timer.start()
			baka_audio.play()
			boom_audio.play()
			return
	super()
	pass
