extends Enemy


func anim_offset():
	match enemy_sprite.animation:
		"idle","attack":
			enemy_sprite.position = Vector2(0,-120) if enemy_sprite.flip_h else Vector2(5,-120)
		"die":
			enemy_sprite.position = Vector2(55,-95) if enemy_sprite.flip_h else Vector2(-55,-95)
		"move_back":
			enemy_sprite.position = Vector2(0,-90)
		"move_front":
			enemy_sprite.position = Vector2(10,-90) if enemy_sprite.flip_h else Vector2(-5,-90)
		"move_normal":
			enemy_sprite.position = Vector2(-10,-95) if enemy_sprite.flip_h else Vector2(5,-95)
	pass


func frame_changed():
	if enemy_sprite.animation == "attack" and enemy_sprite.frame == 14:
		normal_damage_attack(1)
	pass
