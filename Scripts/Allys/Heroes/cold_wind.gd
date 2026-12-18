extends Hero

@export_group("Passive","passive")
@export var passive_slow_buff_scene: PackedScene
@export var passive_freeze_buff_scene: PackedScene
@export_group("Skill1","skill1")
@export var skill1_cold_time_list: Array[float]
@export var skill1_limit_health: int
@export var skill1_bullet_scene: PackedScene
@export var skill1_limit_count: int
@export var skill1_normaled_damage_list: Array[IntSaver]
@export var skill1_angery_buff_scene: PackedScene
@export_group("Skill2","skill2")


@onready var skill_1_timer: Timer = $Skill1Timer
@onready var skill_1_preparation_audio: AudioStreamPlayer = $Skill1PreparationAudio
@onready var skill_1_release_audio: AudioStreamPlayer = $Skill1ReleaseAudio
@onready var skill_1_condition_area: Area2D = $UnitBody/Skill1ConditionArea
@onready var skill_1_relase_marker: Marker2D = $UnitBody/Skill1RelaseMarker

var skill1_locked_pos: Vector2


func _ready() -> void:
	super()
	if skill_levels[1] > 0:
		skill_1_timer.wait_time = skill1_cold_time_list[skill_levels[1]-1]
	pass


func anim_offset():
	match ally_sprite.animation:
		"idle","attack":
			ally_sprite.position = Vector2(-40,-115) if ally_sprite.flip_h else Vector2(40,-115)
		"die":
			ally_sprite.position = Vector2(55,-80) if ally_sprite.flip_h else Vector2(-55,-80)
		"far_attack":
			ally_sprite.position = Vector2(-10,-80) if ally_sprite.flip_h else Vector2(10,-80)
		"move":
			ally_sprite.position = Vector2(20,-105) if ally_sprite.flip_h else Vector2(-25,-105)
		"rebirth":
			ally_sprite.position = Vector2(45,-145) if ally_sprite.flip_h else Vector2(-45,-145)
		"skill1":
			ally_sprite.position = Vector2(5,-175) if ally_sprite.flip_h else Vector2(-5,-175)
		"skill2":
			ally_sprite.position = Vector2(-35,-110) if ally_sprite.flip_h else Vector2(35,-110)
		"skill3":
			ally_sprite.position = Vector2(15,-250) if ally_sprite.flip_h else Vector2(-15,-250)
		"skill4":
			ally_sprite.position = Vector2(-15,-115) if ally_sprite.flip_h else Vector2(10,-115)
	pass


func frame_changed():
	if ally_sprite.animation == "attack" and ally_sprite.frame == 9:
		cause_damage()
	if ally_sprite.animation == "far_attack" and ally_sprite.frame == 9:
		far_attack_frame()
		AudioManager.instance.shoot_audio_1.play()
		far_attack_timer.start()
	if ally_sprite.animation == "skill1" and ally_sprite.frame == 20:
		skill_1_release_audio.play()
		skill_1_timer.start()
		ally_sprite.flip_h = skill1_locked_pos.x < position.x
		var skill1_bullet: Bullet = summon_bullet(skill1_bullet_scene,skill_1_relase_marker.global_position,skill1_locked_pos,0,DataProcess.DamageType.PhysicsDamage)
		skill1_bullet.special_skill_level = skill_levels[1]
		Stage.instance.bullets.add_child(skill1_bullet)
		get_skill_exp(1)
		var power_buff: PropertyBuff = skill1_angery_buff_scene.instantiate()
		buffs.add_child(power_buff)
	pass


func on_normal_attack_hit(enemy:Enemy):
	super(enemy)
	if Stage.instance.stage_environment_tags.has("desert"): return
	var freeze_buff_scene: PackedScene = passive_slow_buff_scene
	if RainSystem.instance != null:
		if RainSystem.instance.current_rain_step > RainSystem.RainStep.None and randf() < 0.5: 
			freeze_buff_scene = passive_freeze_buff_scene
	var freeze_buff: BuffClass = freeze_buff_scene.instantiate()
	enemy.buffs.add_child(freeze_buff)
	pass


func idle_process():
	if skill_levels[1] > 0 and skill_1_timer.is_stopped():
		var target_enemy: Enemy = get_skill1_enemy()
		if target_enemy != null:
			skill1_locked_pos = target_enemy.position
			translate_to_new_state(AllyState.SPECIAL)
			ally_sprite.play("skill1")
			ally_sprite.flip_h = target_enemy.position.x < position.x
			skill_1_preparation_audio.play()
			return
	super()
	pass


func battle():
	if skill_levels[1] > 0 and skill_1_timer.is_stopped() and current_intercepting_enemy != null:
		if current_intercepting_enemy.current_data.health >= skill1_limit_health:
			skill1_locked_pos = current_intercepting_enemy.position
			translate_to_new_state(AllyState.SPECIAL)
			ally_sprite.play("skill1")
			ally_sprite.flip_h = skill1_locked_pos.x < position.x
			skill_1_preparation_audio.play()
	super()
	pass


func get_skill1_enemy() -> Enemy:
	if skill_1_condition_area.get_overlapping_bodies().size() >= skill1_limit_count:
		var back_enemy: Enemy = null
		for body in skill_1_condition_area.get_overlapping_bodies():
			var enemy: Enemy = body.owner
			if back_enemy == null:
				back_enemy = enemy
				continue
			else: back_enemy = enemy if enemy.current_data.health > back_enemy.current_data.health else back_enemy
		return back_enemy
	else:
		var back_enemy: Enemy = null
		for body in skill_1_condition_area.get_overlapping_bodies():
			var enemy: Enemy = body.owner
			if enemy.current_data.health >= skill1_limit_health:
				if back_enemy == null: back_enemy = enemy
				else: back_enemy = enemy if enemy.current_data.health > back_enemy.current_data.health else back_enemy
		return back_enemy
