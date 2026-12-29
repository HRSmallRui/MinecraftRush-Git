extends SkillConditionArea2D

@export var ice_slash_scene: PackedScene
@export var duration_list: Array[FloatSaver]
@export var skill_damage_list: Array[DamageBlock]
@export var slow_buff_scene: PackedScene
@export var freeze_buff_scene: PackedScene
@export var freeze_possible: float

@onready var shadow_template: Sprite2D = $ColdWindTornado/ShadowTemplate
@onready var cold_wind_tornado: AnimatedSprite2D = $ColdWindTornado
@onready var skill_area_collision_shape: CollisionShape2D = $SkillAreaCollisionShape
@onready var release_audio: AudioStreamPlayer = $ReleaseAudio
@onready var duration_timer: Timer = $DurationTimer
@onready var shot_timer: Timer = $ShotTimer
@onready var tornado_audio: AudioStreamPlayer = $TornadoAudio


func _ready() -> void:
	ice_slash_process()
	release_audio_loop_play()
	cold_wind_tornado.modulate.a = 0
	create_tween().tween_property(cold_wind_tornado,"modulate:a",1,0.4)
	duration_timer.wait_time = duration_list[skill_level].saving_float_value
	duration_timer.start()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var skill_damage: DamageBlock = skill_damage_list[skill_level]
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		var damage: int = skill_damage.get_damage()
		enemy.take_damage(damage,DataProcess.DamageType.TrueDamage,0,)
	skill_area_collision_shape.scale *= 0.5
	pass


func ice_slash_release(summon_pos: Vector2):
	var ice_slash: Node2D = ice_slash_scene.instantiate()
	ice_slash.get_node("Mask/Ice").rotation_degrees = randf_range(-10,10)
	add_child(ice_slash)
	ice_slash.global_position = summon_pos
	var shadow_sprite: Sprite2D = Sprite2D.new()
	shadow_sprite.z_index = -1
	shadow_sprite.texture = shadow_template.texture
	shadow_sprite.region_enabled = true
	shadow_sprite.region_rect = shadow_template.region_rect
	shadow_sprite.scale = shadow_template.scale
	add_child(shadow_sprite)
	shadow_sprite.global_position = summon_pos
	EffectManager.instance.play_block_effect(summon_pos,Vector2.ONE,Color.SADDLE_BROWN)
	
	await get_tree().create_timer(0.4,false).timeout
	
	var ice_disappear_tween: Tween = create_tween()
	ice_disappear_tween.tween_property(ice_slash,"modulate:a",0,0.4)
	var shadow_disappear_tween: Tween = create_tween()
	shadow_disappear_tween.tween_property(shadow_sprite,"modulate:a",0,0.4)
	await shadow_disappear_tween.finished
	shadow_sprite.queue_free()
	shadow_sprite.queue_free()
	pass


func ice_slash_process():
	var ice_count: int = 40
	for i in ice_count:
		var summon_pos: Vector2 = Vector2(randf_range(-1,1),randf_range(-1,1)).normalized()
		summon_pos.y *= 0.7
		summon_pos *= lerpf(10,140,float(i)/ice_count)
		summon_pos += position
		summon_pos = Stage.instance.get_closest_enemy_path(summon_pos).curve.get_closest_point(summon_pos)
		ice_slash_release(summon_pos)
		await get_tree().create_timer(0.01,false).timeout
	pass


func release_audio_loop_play():
	for i in 4:
		release_audio.play()
		await get_tree().create_timer(0.1,false).timeout
	pass


func _on_duration_timer_timeout() -> void:
	shot_timer.stop()
	var disappear_tween: Tween = create_tween()
	disappear_tween.tween_property(self,"modulate:a",0,0.5)
	tornado_audio.play()
	await disappear_tween.finished
	queue_free()
	pass # Replace with function body.


func _on_shot_timer_timeout() -> void:
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		var tag_list = Stage.instance.stage_environment_tags
		var buff: BuffClass
		if tag_list.has("desert"):
			buff = slow_buff_scene.instantiate()
		else:
			buff = freeze_buff_scene.instantiate() if randf() < freeze_possible else slow_buff_scene.instantiate()
		buff.duration = 1
		buff.buff_tag = "cold_wind_skill_freeze"
		enemy.buffs.add_child(buff)
	pass # Replace with function body.
