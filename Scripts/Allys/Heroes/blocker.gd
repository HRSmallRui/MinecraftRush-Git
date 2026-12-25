extends Hero


func anim_offset():
	match ally_sprite.animation:
		"idle","attack":
			ally_sprite.position = Vector2(-50,-85) if ally_sprite.flip_h else Vector2(45,-85)
		"die":
			ally_sprite.position = Vector2(65,-85) if ally_sprite.flip_h else Vector2(-65,-85)
		"move":
			ally_sprite.position = Vector2(5,-85) if ally_sprite.flip_h else Vector2(-10,-85)
		"rebirth":
			ally_sprite.position = Vector2(10,-85) if ally_sprite.flip_h else Vector2(-10,-85)
		"skill1":
			ally_sprite.position = Vector2(-10,-85) if ally_sprite.flip_h else Vector2(5,-85)
		"skill2":
			ally_sprite.position = Vector2(0,-90)
		"skill3_end","skill3_loop","skill3_start":
			ally_sprite.position = Vector2(20,-205) if ally_sprite.flip_h else Vector2(-20,-205)
		"skill4":
			ally_sprite.position = Vector2(-15,-90) if ally_sprite.flip_h else Vector2(15,-90)
		"teleport_finished":
			ally_sprite.position = Vector2(-115,-150) if ally_sprite.flip_h else Vector2(110,-150)
		"teleport_move":
			ally_sprite.position = Vector2(65,-105) if ally_sprite.flip_h else Vector2(-70,-105)
		"teleport_start":
			ally_sprite.position = Vector2(-10,-165) if ally_sprite.flip_h else Vector2(5,-165)
	pass


func frame_changed():
	
	pass
