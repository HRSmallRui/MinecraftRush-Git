extends Hero

@export var dizness_buff_scene: PackedScene
@export_group("Passive","passive")
@export var passive_slow_buff_scene: PackedScene
@export var passive_dizness_possible: float
@export var passive_dizness_duration: float
@export_group("Skill1","skill1")
@export var skill1_summon_bullet_scene: PackedScene
@export var skill1_explosion_damage_list: Array[DamageBlock]
@export var skill1_skill_area_scene: PackedScene
@export_group("Skill2","skill2")
@export var skill2_bullet_count_list: Array[int]
@export var skill2_bullet_damage: DamageBlock
@export var skill2_bullet_scene: PackedScene
@export var skill2_interval_limit_length: float
@export_group("Skill3","skill3")
@export var skill3_damage_per_count_list: Array[int]
@export var skill3_armor_broken_buff_scene: PackedScene
@export var skill3_point_move_speed: float
@export_group("Skill4","skill4")
@export var skill4_tower_duration_list: Array[FloatSaver]
@export var skill4_tower_scene: PackedScene
@export var skill4_shell_damage: DamageBlock

@onready var move_particle: GPUParticles2D = $UnitBody/MoveParticle
@onready var move_particle_marker: Marker2D = $UnitBody/MoveParticleMarker
@onready var move_particle_flip_marker: Marker2D = $UnitBody/MoveParticleFlipMarker
@onready var attack_area: Area2D = $UnitBody/AttackArea
@onready var attack_marker: Marker2D = $UnitBody/AttackMarker
@onready var attack_flip_marker: Marker2D = $UnitBody/AttackFlipMarker
@onready var attack_audio: AudioStreamPlayer = $AttackAudio
@onready var move_audio: AudioStreamPlayer = $MoveAudio
@onready var skill_1_marker: Marker2D = $UnitBody/Skill1Marker
@onready var skill_1_flip_marker: Marker2D = $UnitBody/Skill1FlipMarker
@onready var skill_1_condition_area: Area2D = $UnitBody/Skill1ConditionArea
@onready var skill_1_timer: Timer = $Skill1Timer
@onready var skill_2_condition_area: Area2D = $UnitBody/Skill2ConditionArea
@onready var skill_2_timer: Timer = $Skill2Timer
@onready var skill_2_trace_area: Area2D = $UnitBody/Skill2TraceArea
@onready var missile_release_audio: AudioStreamPlayer = $MissileReleaseAudio
@onready var skill_3_ray: Line2D = $Skill3Ray
@onready var end_point_particle: GPUParticles2D = $EndPointParticle
@onready var start_point_particle: GPUParticles2D = $StartPointParticle
@onready var skill_3_timer: Timer = $Skill3Timer
@onready var skill_3_condition_area: Area2D = $UnitBody/Skill3ConditionArea
@onready var skill_3_shot_timer: Timer = $Skill3ShotTimer
@onready var skill_3_duration_timer: Timer = $Skill3DurationTimer
@onready var skill_3_marker: Marker2D = $UnitBody/Skill3Marker
@onready var skill_3_flip_marker: Marker2D = $UnitBody/Skill3FlipMarker
@onready var skill_3_attack_area: Area2D = $EndPointParticle/Skill3AttackArea
@onready var ray_audio: AudioStreamPlayer = $RayAudio
@onready var ray_elec_audio: AudioStreamPlayer = $RayElecAudio
@onready var skill_4_timer: Timer = $Skill4Timer
@onready var skill_4_condition_area: Area2D = $UnitBody/Skill4ConditionArea
@onready var skill_4_audio: AudioStreamPlayer = $Skill4Audio

var skill1_linked_pos: Vector2
var skill3_linked_enemy_path: EnemyPath
var skill3_current_progress: float


func _ready() -> void:
	super()
	skill_3_ray.hide()
	start_point_particle.hide()
	end_point_particle.hide()
	pass


func _process(delta: float) -> void:
	super(delta)
	if ally_sprite.animation == "skill3_loop":
		set_skill3_point_move(delta)
	pass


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
	
	if ally_sprite.animation == "skill1" and ally_sprite.frame == 13:
		skill1_release()
		skill_1_timer.start()
		get_skill_exp(1)
		AudioManager.instance.shoot_audio_1.play()
	
	if ally_sprite.animation == "skill2" and ally_sprite.frame == 15:
		skill2_release()
		skill_2_timer.start()
		get_skill_exp(2)
	
	if ally_sprite.animation == "skill3_start" and ally_sprite.frame == 20:
		translate_to_new_state(AllyState.SPECIAL)
		skill3_release()
		skill_3_timer.start()
		get_skill_exp(3)
	
	if ally_sprite.animation == "skill4" and ally_sprite.frame == 19:
		skill4_release()
		skill_4_timer.start()
		get_skill_exp(4)
		skill_4_audio.play()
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
	var damage_rate: float = HeroBlockerPassiveDamageRateGetter.instance.get_damage_rate(enemy_damaged_list.size())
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


func idle_process():
	super()
	if ally_sprite.animation == "idle":
		if skill_levels[1] > 0 and skill_1_timer.is_stopped() and skill_1_condition_area.has_overlapping_bodies():
			ally_sprite.play("skill1")
			var random_enemy: Enemy = skill_1_condition_area.get_overlapping_bodies().pick_random().owner
			var enemy_path: EnemyPath = random_enemy.get_parent()
			var target_curve: Curve2D = enemy_path.curve
			skill1_linked_pos = target_curve.sample_baked(random_enemy.progress + 120)
			ally_sprite.flip_h = skill1_linked_pos.x < position.x
			return
		if skill_levels[2] > 0 and skill_2_timer.is_stopped() and skill_2_condition_area.has_overlapping_bodies():
			ally_sprite.play("skill2")
			return
		if skill_levels[3] > 0 and skill_3_timer.is_stopped() and skill_3_condition_area.has_overlapping_bodies():
			skill3_linked_enemy_path = get_skill3_enemy_path()
			if skill3_linked_enemy_path != null:
				ally_sprite.play("skill3_start")
				return
		if skill_levels[4] > 0 and skill_4_timer.is_stopped() and skill_4_condition_area.has_overlapping_bodies():
			ally_sprite.play("skill4")
			return
	pass


func battle():
	if ally_sprite.animation == "idle":
		if skill_levels[1] > 0 and skill_1_timer.is_stopped() and skill_1_condition_area.has_overlapping_bodies() and current_intercepting_enemy != null:
			ally_sprite.play("skill1")
			var random_enemy: Enemy = current_intercepting_enemy
			var enemy_path: EnemyPath = random_enemy.get_parent()
			var target_curve: Curve2D = enemy_path.curve
			skill1_linked_pos = target_curve.sample_baked(random_enemy.progress + 120)
			return
		if skill_levels[2] > 0 and skill_2_timer.is_stopped():
			ally_sprite.play("skill2")
			return
		if skill_levels[4] > 0 and skill_4_timer.is_stopped():
			ally_sprite.play("skill4")
			return
	super()
	pass


func skill1_release():
	var summon_pos: Vector2 = skill_1_flip_marker.global_position if ally_sprite.flip_h else skill_1_marker.global_position
	for i in 3:
		var spawn_bullet: Bullet = skill1_summon_bullet_scene.instantiate()
		spawn_bullet.global_position = summon_pos
		spawn_bullet.target_position = skill1_linked_pos
		spawn_bullet.target_position += Vector2(randf_range(-1,1),randf_range(-1,1)).normalized() * randf_range(1,25)
		Stage.instance.bullets.add_child(spawn_bullet)
	pass


func skill2_release():
	var enemy_list: Array[Enemy]
	for body in skill_2_trace_area.get_overlapping_bodies():
		enemy_list.append(body.owner)
	var summon_pos: Vector2 = hurt_box.global_position
	
	for i in skill2_bullet_count_list[skill_levels[2]-1]:
		var missile: Bullet = skill2_bullet_scene.instantiate()
		missile.position = summon_pos
		if enemy_list.is_empty():
			missile.target_position = get_random_position(800,1600)
		else:
			missile.target_position = enemy_list[0].position
			var erase_pos: Vector2 = enemy_list[0].position
			var next_array: Array[Enemy] = enemy_list.duplicate()
			for enemy in enemy_list:
				if enemy.position.distance_to(erase_pos) < skill2_interval_limit_length:
					next_array.erase(enemy)
			enemy_list = next_array
		Stage.instance.bullets.add_child(missile)
		EffectManager.instance.play_explosion_effect(summon_pos)
		missile_release_audio.play()
		await get_tree().create_timer(0.05,false).timeout
	pass


func get_random_position(min_length: float, max_length: float) -> Vector2:
	var direction: Vector2 = Vector2(randf_range(-1,1),randf_range(-1,1)).normalized()
	var pos: Vector2 = direction * randf_range(min_length,max_length)
	return Stage.instance.get_closest_enemy_path(pos+position).curve.get_closest_point(pos+position)


func skill3_release():
	ally_sprite.play("skill3_loop")
	skill_3_shot_timer.start()
	skill_3_duration_timer.start()
	skill_3_ray.show()
	start_point_particle.show()
	end_point_particle.show()
	skill_3_timer.start()
	ray_audio.play()
	ray_elec_audio.play()
	set_skill3_point_move(0)
	pass


func _on_skill_3_shot_timer_timeout() -> void:
	EffectManager.instance.play_smoke_effect(end_point_particle.position)
	var enemy_list: Array[Enemy]
	for body in skill_3_attack_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		enemy_list.append(enemy)
	var damage_rate: float = HeroBlockerPassiveDamageRateGetter.instance.get_damage_rate(enemy_list.size())
	for enemy in  enemy_list:
		var damage: int = skill3_damage_per_count_list[skill_levels[3]-1] * damage_rate
		enemy.take_damage(damage,DataProcess.DamageType.TrueDamage,0,true,null,false,true)
		var broken_buff: PropertyBuff = skill3_armor_broken_buff_scene.instantiate()
		enemy.buffs.add_child(broken_buff)
	pass # Replace with function body.


func _on_skill_3_duration_timer_timeout() -> void:
	skill3_stop()
	pass # Replace with function body.


func skill3_stop():
	skill_3_shot_timer.stop()
	skill_3_duration_timer.stop()
	ally_sprite.play("skill3_end")
	skill_3_ray.hide()
	start_point_particle.hide()
	end_point_particle.hide()
	ray_audio.stop()
	ray_elec_audio.stop()
	#translate_to_new_state(AllyState.IDLE)
	pass


func get_skill3_enemy_path() -> EnemyPath:
	var valid_enemy: Enemy
	for body in skill_3_condition_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		if enemy.get_groups().has("special"): continue
		if valid_enemy == null:
			valid_enemy = enemy
		else:
			valid_enemy = enemy if enemy.get_remaining_progress() < valid_enemy.get_remaining_progress() else valid_enemy
	if valid_enemy == null: return null
	skill3_current_progress = valid_enemy.progress + 50
	return valid_enemy.get_parent() as EnemyPath


func set_skill3_point_move(delta_time: float):
	start_point_particle.position = skill_3_flip_marker.global_position if ally_sprite.flip_h else skill_3_marker.global_position
	if skill3_linked_enemy_path != null:
		end_point_particle.position = skill3_linked_enemy_path.curve.sample_baked(skill3_current_progress)
	skill_3_ray.set_point_position(0,start_point_particle.position)
	skill_3_ray.set_point_position(1,end_point_particle.position)
	skill3_current_progress -= skill3_point_move_speed * delta_time * UnitData.speed_unit
	pass


func die(explosion: bool):
	super(explosion)
	if ally_sprite.animation == "skill3_loop":
		skill3_stop()
	pass


func move(target_pos: Vector2):
	super(target_pos)
	if ally_sprite.animation == "skill3_loop":
		skill3_stop()
	pass


func skill4_release():
	var skill_tower: SkillConditionArea2D = skill4_tower_scene.instantiate()
	skill_tower.position = position
	skill_tower.skill_level = skill_levels[4]
	Stage.instance.bullets.add_child(skill_tower)
	EffectManager.instance.play_explosion_effect(position)
	EffectManager.instance.play_smoke_effect(position)
	pass


func recover_all_colddown_times():
	skill_1_timer.stop()
	skill_2_timer.stop()
	skill_3_timer.stop()
	skill_4_timer.stop()
	pass
