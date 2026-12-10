extends Enemy

@onready var skeleton_explosion_audio: AudioStreamPlayer = $SkeletonExplosionAudio


func anim_offset():
	match enemy_sprite.animation:
		"idle","attack":
			enemy_sprite.position = Vector2(5,-115) if enemy_sprite.flip_h else Vector2(-5,-115)
		"die":
			enemy_sprite.position = Vector2(85,-100) if enemy_sprite.flip_h else Vector2(-85,-100)
		"far_attack":
			enemy_sprite.position = Vector2(-5,-95) if enemy_sprite.flip_h else Vector2(5,-95)
		"move_back":
			enemy_sprite.position = Vector2(-5,-85) if enemy_sprite.flip_h else Vector2(5,-85)
		"move_front":
			enemy_sprite.position = Vector2(0,-90)
		"move_normal":
			enemy_sprite.position = Vector2(20,-95) if enemy_sprite.flip_h else Vector2(-20,-95)
	pass


func frame_changed():
	if enemy_sprite.animation == "attack" and enemy_sprite.frame == 14:
		normal_damage_attack()
	if enemy_sprite.animation == "far_attack" and enemy_sprite.frame == 16:
		normal_far_attack_frame()
	pass


func dead_body_explosion_audio_play():
	skeleton_explosion_audio.play()
	pass
