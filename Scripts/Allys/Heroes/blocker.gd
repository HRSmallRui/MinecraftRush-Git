extends Hero

@export var dizness_buff_scene: PackedScene
@export_group("Passive","passive")
@export var passive_damage_count_rate_list: Array[float]
@export var passive_slow_buff_scene: PackedScene
@export var passive_dizness_possible: float
@export var passive_dizness_duration: float

@onready var move_particle: GPUParticles2D = $UnitBody/MoveParticle
@onready var move_particle_marker: Marker2D = $UnitBody/MoveParticleMarker
@onready var move_particle_flip_marker: Marker2D = $UnitBody/MoveParticleFlipMarker
@onready var attack_area: Area2D = $UnitBody/AttackArea
@onready var attack_marker: Marker2D = $UnitBody/AttackMarker
@onready var attack_flip_marker: Marker2D = $UnitBody/AttackFlipMarker
@onready var attack_audio: AudioStreamPlayer = $AttackAudio
@onready var move_audio: AudioStreamPlayer = $MoveAudio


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
		"teleport":
			ally_sprite.position = Vector2(-10,-165) if ally_sprite.flip_h else Vector2(5,-165)
	
	move_particle.emitting = ally_sprite.animation == "teleport_move"
	move_particle.position = move_particle_flip_marker.position if ally_sprite.flip_h else move_particle_marker.position
	pass


func frame_changed():
	if ally_sprite.animation == "teleport" and ally_sprite.frame == 42:
		intercepting_area.position = teleport_target_position
		current_data.unit_move_speed = 8
		move_animation(teleport_target_position)
		ally_sprite.play("teleport_move")
		move_audio.play()
		if move_tween != null:
			move_tween.finished.connect(teleport_finished)
	
	if ally_sprite.animation == "attack" and ally_sprite.frame == 17:
		normal_attack()
		attack_audio.play()
	pass


func teleport_move(target_pos: Vector2):
	station_position = target_pos
	if ally_sprite.animation == "teleport_move":
		teleport_target_position = target_pos
		move_animation(target_pos)
		if move_tween != null:
			move_tween.finished.connect(teleport_finished)
		intercepting_area.position = teleport_target_position
		ally_sprite.play("teleport_move")
		return
	super(target_pos)
	body_collision.disabled = true
	hurt_box.collision_layer = 0
	pass


func teleport_finished():
	move_audio.stop()
	ally_sprite.play("teleport_finished")
	change_collision_layer(CollisionLayerType.AllyIdle)
	body_collision.disabled = false
	current_data.update_move_speed()
	pass


func normal_attack():
	attack_area.position = attack_flip_marker.position if ally_sprite.flip_h else attack_marker.position
	await get_tree().physics_frame
	await get_tree().physics_frame
	var enemy_damaged_list: Array[Enemy]
	for area in attack_area.get_overlapping_areas():
		var enemy: Enemy = area.owner
		enemy_damaged_list.append(enemy)
	var damage_rate: float = get_damage_rate(enemy_damaged_list.size())
	for enemy in enemy_damaged_list:
		var slow_buff: PropertyBuff = passive_slow_buff_scene.instantiate()
		if enemy == current_intercepting_enemy and randf() < passive_dizness_possible:
			slow_buff = dizness_buff_scene.instantiate()
			slow_buff.buff_tag = "BlockerDiznessBuff"
			slow_buff.duration = passive_dizness_duration
		enemy.buffs.add_child(slow_buff)
		var current_damage: int = randi_range(current_data.near_damage_low,current_data.near_damage_high)
		enemy.take_damage(current_damage * damage_rate, DataProcess.DamageType.PhysicsDamage,0,false,self,false,true)
		get_exp(current_damage * hero_property_block.xp_speed_rate)
	
	if not enemy_damaged_list.is_empty():
		AudioManager.instance.battle_audio_play()
	pass


func get_damage_rate(enemy_count: int) -> float:
	return passive_damage_count_rate_list[clampi(enemy_count,0,passive_damage_count_rate_list.size()-1)]
