extends Enemy

@onready var skeleton_explosion_audio: AudioStreamPlayer = $SkeletonExplosionAudio
@onready var attack_audio: AudioStreamPlayer = $AttackAudio


func anim_offset():
	match enemy_sprite.animation:
		"idle","attack":
			enemy_sprite.position = Vector2(15,-120) if enemy_sprite.flip_h else Vector2(-15,-120)
		"die":
			enemy_sprite.position = Vector2(80,-90) if enemy_sprite.flip_h else Vector2(-75,-90)
		"move_back":
			enemy_sprite.position = Vector2(0,-85)
		"move_front":
			enemy_sprite.position = Vector2(5,-85) if enemy_sprite.flip_h else Vector2(-5,-85)
		"move_normal":
			enemy_sprite.position = Vector2(0,-90)
	pass


func frame_changed():
	if enemy_sprite.animation == "attack":
		if enemy_sprite.frame == 10 or enemy_sprite.frame == 21:
			normal_damage_attack(0.5,DataProcess.DamageType.TrueDamage)
			attack_audio.play()
	pass


func dead_body_explosion_audio_play():
	skeleton_explosion_audio.play()
	pass
