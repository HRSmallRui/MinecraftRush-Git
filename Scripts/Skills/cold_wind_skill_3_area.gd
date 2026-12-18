extends SkillConditionArea2D

@export var skill_damage_list: Array[DamageBlock]
@export var skill_duration_list: Array[FloatSaver]
@export var skill_dot_damage: IntSaver
@export var skill_slow_buff_scene: PackedScene
@export var ice_slash_scene: PackedScene

@onready var skill_3_release_audio: AudioStreamPlayer = $Skill3ReleaseAudio
@onready var skill_3_damaged_audio: AudioStreamPlayer = $Skill3DamagedAudio
@onready var free_timer: Timer = $FreeTimer
@onready var dot_timer: Timer = $DotTimer
@onready var shadow_template: Sprite2D = $ShadowTemplate


func _ready() -> void:
	ice_animation()
	free_timer.wait_time = skill_duration_list[skill_level-1].saving_float_value
	free_timer.start()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var has_damaged: bool = false
	var damage_block: DamageBlock = skill_damage_list[skill_level-1]
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		var damage: int = damage_block.get_damage()
		enemy.take_damage(damage,DataProcess.DamageType.TrueDamage,0,false,null,true,true)
		has_damaged = true
	if has_damaged: skill_3_damaged_audio.play()
	pass


func ice_animation():
	skill_3_release_audio.play()
	for i in 32:
		var ice_slash: Node2D = ice_slash_scene.instantiate()
		var random_pos: Vector2
		match i % 4:
			0: random_pos = Vector2(randf_range(0,1),randf_range(0,1))
			1: random_pos = Vector2(randf_range(-1,0),randf_range(0,1))
			2: random_pos = Vector2(randf_range(0,1),randf_range(-1,0))
			3: random_pos = Vector2(randf_range(-1,0),randf_range(-1,0))
		random_pos *= 207 * randf()
		random_pos.y *= 0.7
		random_pos = Stage.instance.get_closest_enemy_path(random_pos+position).curve.get_closest_point(random_pos+position)
		add_child(ice_slash)
		ice_slash.global_position = random_pos
		ice_slash.get_node("Mask/Ice").rotation_degrees = randf_range(-18,18)
		EffectManager.instance.play_block_effect(ice_slash.global_position,Vector2.ONE,Color.SADDLE_BROWN)
		var shadow: Sprite2D = Sprite2D.new()
		shadow.texture = shadow_template.texture
		shadow.region_enabled = true
		shadow.region_rect = shadow_template.region_rect
		shadow.scale = shadow_template.scale
		shadow.position = ice_slash.position
		shadow.z_index = shadow_template.z_index
		add_child(shadow)
		var target_scale: Vector2 = shadow.scale
		shadow.scale = Vector2.ZERO
		create_tween().tween_property(shadow,"scale",target_scale,0.2)
		await get_tree().create_timer(0.01,false).timeout
	pass


func _on_dot_timer_timeout() -> void:
	var damage: int = skill_dot_damage.saving_int_value
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		enemy.take_damage(damage,DataProcess.DamageType.TrueDamage,0,false)
		var slow_buff: PropertyBuff = skill_slow_buff_scene.instantiate()
		enemy.buffs.add_child(slow_buff)
	pass # Replace with function body.


func _on_free_timer_timeout() -> void:
	dot_timer.stop()
	var disappear_tween: Tween = create_tween()
	disappear_tween.tween_property(self,"modulate:a",0,0.5)
	await disappear_tween.finished
	queue_free()
	pass # Replace with function body.
