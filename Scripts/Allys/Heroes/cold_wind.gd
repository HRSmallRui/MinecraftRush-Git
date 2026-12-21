extends Hero

@export var dizness_buff_scene: PackedScene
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
@export var skill2_release_possible: float
@export var skill2_first_damage_rate_list: Array[float]
@export var skill2_first_damage_broken_rate: float
@export var skill2_latter_damage_rate: float
@export var skill2_dizness_duration: float
@export_group("Skill3","skill3")
@export var skill3_limit_count: int
@export var skill3_damage_list: Array[DamageBlock]
@export var skill3_duration_list: Array[FloatSaver]
@export var skill3_slow_buff_scene: PackedScene
@export var skill3_dot_damage: IntSaver
@export var skill3_skill_area_scene: PackedScene
@export_group("Skill4","skill4")
@export var skill4_normal_percentage_rate_list: Array[FloatSaver]
@export var skill4_miniboss_percentage_rate_list: Array[FloatSaver]
@export var skill4_bullet_scene: PackedScene
@export var skill4_normaled_damage_rate: float

@onready var skill_1_timer: Timer = $Skill1Timer
@onready var skill_1_preparation_audio: AudioStreamPlayer = $Skill1PreparationAudio
@onready var skill_1_release_audio: AudioStreamPlayer = $Skill1ReleaseAudio
@onready var skill_1_condition_area: Area2D = $UnitBody/Skill1ConditionArea
@onready var skill_1_relase_marker: Marker2D = $UnitBody/Skill1RelaseMarker
@onready var skill_2_timer: Timer = $Skill2Timer
@onready var skill_2_release_audio: AudioStreamPlayer = $Skill2ReleaseAudio
@onready var skill_3_condition_area: Area2D = $UnitBody/Skill3ConditionArea
@onready var skill_3_timer: Timer = $Skill3Timer
@onready var skill_4_timer: Timer = $Skill4Timer
@onready var skill_4_preparation_audio: AudioStreamPlayer = $Skill4PreparationAudio

var skill1_locked_pos: Vector2
var skill4_locked_pos: Vector2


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
	
	if ally_sprite.animation == "skill2":
		if ally_sprite.frame == 8 or ally_sprite.frame == 13 or ally_sprite.frame == 19  or ally_sprite.frame == 25:
			var damage_rate: float = skill2_first_damage_rate_list[skill_levels[2]-1]
			current_data.near_damage_low *= damage_rate
			current_data.near_damage_high *= damage_rate
			cause_damage(0,DataProcess.DamageType.PhysicsDamage,skill2_first_damage_broken_rate)
			current_data.update_near_damage()
		if ally_sprite.frame == 38:
			skill_2_release_audio.play()
			var damage: int = randi_range(current_data.near_damage_low,current_data.near_damage_high) * skill2_latter_damage_rate
			if current_intercepting_enemy != null:
				var dizness_buff: DiznessBuff = dizness_buff_scene.instantiate()
				dizness_buff.buff_tag = "ColdWindDizness"
				dizness_buff.duration = skill2_dizness_duration
				current_intercepting_enemy.buffs.add_child(dizness_buff)
				var summon_pos: Vector2 = current_intercepting_enemy.hurt_box.global_position
				TextEffect.text_effect_show("重击！",TextEffect.TextEffectType.Barrack,summon_pos + Vector2(randf_range(-10,10),randf_range(-10,10)))
				get_skill_exp(2)
				current_intercepting_enemy.take_damage(damage,DataProcess.DamageType.ExplodeDamage,0,false,self,true,true)
	
	if ally_sprite.animation == "skill3" and ally_sprite.frame == 26:
		skill3_release()
		skill_3_timer.start()
		get_skill_exp(3)
	
	if ally_sprite.animation == "skill4" and ally_sprite.frame == 24:
		skill_4_timer.start()
		get_skill_exp(4)
		skill4_release()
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
	super()
	if ally_sprite.animation == "idle":
		if skill_levels[4] > 0 and skill_4_timer.is_stopped() and far_attack_area.has_overlapping_bodies():
			var target_enemy: Enemy = get_skill4_enemy()
			if target_enemy != null:
				skill4_locked_pos = target_enemy.hurt_box.global_position
				ally_sprite.flip_h = skill4_locked_pos.x < position.x
				ally_sprite.play("skill4")
				skill_4_preparation_audio.play()
				return
		
		if skill_levels[1] > 0 and skill_1_timer.is_stopped():
			var target_enemy: Enemy = get_skill1_enemy()
			if target_enemy != null:
				skill1_locked_pos = target_enemy.position
				translate_to_new_state(AllyState.SPECIAL)
				ally_sprite.play("skill1")
				ally_sprite.flip_h = target_enemy.position.x < position.x
				skill_1_preparation_audio.play()
				return
		if skill_levels[3] > 0 and skill_3_timer.is_stopped() and skill_3_condition_area.get_overlapping_bodies().size() >= skill3_limit_count:
			translate_to_new_state(AllyState.SPECIAL)
			ally_sprite.play("skill3")
			return
	pass


func battle():
	if ally_sprite.animation == "idle":
		if skill_levels[1] > 0 and skill_1_timer.is_stopped() and current_intercepting_enemy != null:
			if current_intercepting_enemy.current_data.health >= skill1_limit_health:
				skill1_locked_pos = current_intercepting_enemy.position
				translate_to_new_state(AllyState.SPECIAL)
				ally_sprite.play("skill1")
				ally_sprite.flip_h = skill1_locked_pos.x < position.x
				skill_1_preparation_audio.play()
				return
		if skill_levels[2] > 0 and skill_2_timer.is_stopped() and randf() < skill2_release_possible and normal_attack_timer.is_stopped():
			ally_sprite.play("skill2")
			skill_2_timer.start()
			normal_attack_timer.start()
			return
		
		if skill_levels[3] > 0 and skill_3_timer.is_stopped():
			translate_to_new_state(AllyState.SPECIAL)
			ally_sprite.play("skill3")
			return
		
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


func skill3_release():
	var skill_area: SkillConditionArea2D = skill3_skill_area_scene.instantiate()
	skill_area.skill_level = skill_levels[3]
	skill_area.position = position
	Stage.instance.bullets.add_child(skill_area)
	pass


func get_skill4_enemy() -> Enemy:
	var back_enemy: Enemy = null
	for body in far_attack_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		if enemy.enemy_type == Enemy.EnemyType.Boss: continue
		if back_enemy == null:
			back_enemy = enemy
			continue
		back_enemy = enemy if enemy.current_data.health > back_enemy.current_data.health else back_enemy
	return back_enemy


func skill4_release():
	var kill_arrow: Bullet = skill4_bullet_scene.instantiate()
	kill_arrow.special_skill_level = skill_levels[4]
	var summon_pos: Vector2 = far_attack_marker_flip.global_position if ally_sprite.flip_h else far_attack_marker.global_position
	kill_arrow.position = summon_pos
	kill_arrow.damage = randi_range(current_data.far_damage_low,current_data.far_damage_high)
	kill_arrow.damage *= skill4_normaled_damage_rate
	var newest_enemy: Enemy = get_skill4_enemy()
	if newest_enemy != null:
		skill4_locked_pos = newest_enemy.hurt_box.global_position
	kill_arrow.target_position = skill4_locked_pos
	Stage.instance.bullets.add_child(kill_arrow)
	AudioManager.instance.magic_shoot_heavy_audio.play()
	AudioManager.instance.shoot_audio_2.play()
	var text_pos: Vector2 = hurt_box.global_position + Vector2(randf_range(-20,20),randf_range(-20,5))
	TextEffect.text_effect_show("唰！",TextEffect.TextEffectType.Magic,text_pos)
	EffectManager.instance.play_explosion_effect(summon_pos,Vector2.ONE,Color.SKY_BLUE)
	pass
