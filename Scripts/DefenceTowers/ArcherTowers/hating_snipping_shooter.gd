extends Shooter

@export_group("Skill1")
@export var skill1_bullet_scene: PackedScene
@export var super_percentage_list: Array[FloatSaver]
@export var miniboss_percentage_list: Array[FloatSaver]
@export var boss_percentage_list: Array[FloatSaver]
@export_group("Skill2")
@export var snow_lightning_rate_list: Array[FloatSaver]
@export var broken_rate: float

@onready var shoot_audio: AudioStreamPlayer = $ShootAudio
@onready var reloading_audio: AudioStreamPlayer = $ReloadingAudio
@onready var power_gun_aduio: AudioStreamPlayer = $PowerGunAduio
@onready var power_shoot_audio: AudioStreamPlayer = $PowerShootAudio
@onready var smoke_particle: GPUParticles2D = $SmokeParticle
@onready var fire_particle: GPUParticles2D = $FireParticle
@onready var tower_ignore_area: Area2D = $"../../TowerIgnoreArea"
@onready var skill_1_timer: Timer = $Skill1Timer
@onready var power_shoot_marker: Marker2D = $PowerShootMarker
@onready var power_shoot_marker_flip: Marker2D = $PowerShootMarkerFlip

var locked_enemy: Enemy
var locked_position: Vector2


func anim_offset():
	match animation:
		"shoot_back","shoot_front","idle_front":
			offset = Vector2(-15,0) if flip_h else Vector2.ZERO
		"skill1_shoot":
			offset = Vector2(-15,-10) if flip_h else Vector2(-2,-10)
	pass


func shoot_audio_play():
	if AudioManager.instance.registor_oneshot_audio_list.has(shoot_audio.stream): return
	shoot_audio.play()
	AudioManager.instance.oneshot_frame_free_audio_regist(shoot_audio.stream)
	pass


func frame_condition():
	if animation == "shoot_back" or animation == "shoot_front":
		if frame == 39:
			if !AudioManager.instance.registor_oneshot_audio_list.has(reloading_audio.stream):
				reloading_audio.play()
				AudioManager.instance.oneshot_frame_free_audio_regist(reloading_audio.stream)
		if frame == summon_frame:
			var summon_pos: Vector2 = front_flip.global_position if flip_h else front_no_flip.global_position
			EffectManager.instance.play_explosion_effect(summon_pos,Vector2.ONE*0.2,Color.WHITE,1)
			smoke_process(summon_pos)
			fire_process(summon_pos)
			shoot_audio_play()
			var bullet: Bullet = summon_bullet(summon_pos,locked_position)
			if tower.tower_skill_levels[1] > 0:
				bullet.broken_rate = broken_rate
				bullet.special_skill_level = 1
	if animation == "skill1_shoot" and frame == 42:
		power_shoot_audio.play()
		var summon_pos: Vector2 = power_shoot_marker_flip.global_position if flip_h else power_shoot_marker.global_position
		EffectManager.instance.play_explosion_effect(summon_pos,Vector2.ONE*0.2,Color.WHITE,1)
		smoke_process(summon_pos,0.5)
		fire_process(summon_pos,100)
		var bullet: Bullet = summon_bullet(summon_pos,locked_position,skill1_bullet_scene)
		bullet.damage *= 1.5
		bullet.special_skill_level = tower.tower_skill_levels[0]
	if animation == "skill1_shoot" and frame == 69:
		power_gun_aduio.play()
	pass


func smoke_process(summon_pos: Vector2, waiting_time: float = 1):
	smoke_particle.global_position = summon_pos
	smoke_particle.emitting = true
	await get_tree().create_timer(waiting_time,false).timeout
	smoke_particle.emitting = false
	pass


func fire_process(summon_pos: Vector2, amount: int = 50):
	fire_particle.global_position = summon_pos
	fire_particle.amount = amount
	fire_particle.emitting = true
	pass


func _process(delta: float) -> void:
	super(delta)
	if locked_enemy != null:
		locked_position = locked_enemy.hurt_box.global_position
		flip_h = locked_enemy.position.x < tower.position.x
	pass


func shoot():
	var target_list: Array[Node2D] = get_target_list()
	
	if skill_1_timer.is_stopped() and tower.tower_skill_levels[0] > 0:
		for body in target_list:
			var enemy: Enemy = body.owner
			if enemy == null: continue
			if locked_enemy == null:
				locked_enemy = enemy
			else:
				if locked_enemy.enemy_type == Enemy.EnemyType.Boss and enemy.enemy_type < Enemy.EnemyType.Boss: locked_enemy = enemy
				else:
					locked_enemy = enemy if enemy.current_data.health > locked_enemy.current_data.health else locked_enemy
		if locked_enemy == null: return
		play("skill1_shoot")
		skill_1_timer.start()
		power_gun_aduio.play()
	else:
		for body in target_list:
			var enemy: Enemy = body.owner
			if enemy == null: continue
			if locked_enemy == null:
				locked_enemy = enemy
			else:
				locked_enemy = enemy if enemy.current_data.health > locked_enemy.current_data.health else locked_enemy
		if locked_enemy == null: return
		play("shoot_front")
	pass


func get_target_list() -> Array[Node2D]:
	var target_list: Array[Node2D]
	for body in tower.tower_area.get_overlapping_bodies():
		target_list.append(body)
	for body in tower_ignore_area.get_overlapping_bodies():
		target_list.erase(body)
	return target_list
