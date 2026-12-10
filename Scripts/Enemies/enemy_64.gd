extends Enemy

@export var freeze_dot_buff_scene: PackedScene
@export var heal_data_per_count: int

@onready var attack_area: Area2D = $UnitBody/AttackArea
@onready var attack_audio: AudioStreamPlayer = $AttackAudio


func anim_offset():
	match enemy_sprite.animation:
		"idle","attack":
			enemy_sprite.position = Vector2(10,-270) if enemy_sprite.flip_h else Vector2(-10,-270)
		"die":
			enemy_sprite.position = Vector2(-75,-185) if enemy_sprite.flip_h else Vector2(80,-185)
		"move_back":
			enemy_sprite.position = Vector2(0,-200)
		"move_front":
			enemy_sprite.position = Vector2(5,-190) if enemy_sprite.flip_h else Vector2(-5,-190)
		"move_normal":
			enemy_sprite.position = Vector2(-20,-205) if enemy_sprite.flip_h else Vector2(20,-205)
	pass


func frame_changed():
	if enemy_sprite.animation == "attack" and enemy_sprite.frame == 21:
		attack_audio.play()
		for body in attack_area.get_overlapping_bodies():
			var ally: Ally = body.owner
			var freeze_dot_buff: DotBuff = freeze_dot_buff_scene.instantiate()
			ally.buffs.add_child(freeze_dot_buff)
			var damage: int = randi_range(current_data.near_damage_low,current_data.near_damage_high)
			ally.take_damage(damage,DataProcess.DamageType.PhysicsDamage,0,false,self,false,true,)
	pass


func _on_heal_timer_timeout() -> void:
	if enemy_state != EnemyState.DIE:
		current_data.heal(heal_data_per_count)
	pass # Replace with function body.
