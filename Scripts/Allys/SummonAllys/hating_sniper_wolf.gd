extends SummonAlly

@export var reinforce_time_list: Array[FloatSaver]
@export var heal_data: int
@export var heal_effect_scene: PackedScene

@onready var reinforce_timer: Timer = $ReinforceTimer
@onready var attack_audio: AudioStreamPlayer = $AttackAudio
@onready var heal_area: Area2D = $UnitBody/HealArea


func rebirth():
	
	pass


func _ready() -> void:
	super()
	reinforce_timer.wait_time = reinforce_time_list[level-1].saving_float_value
	reinforce_timer.start()
	var target_pos: Vector2 = position
	var start_position: Vector2 = position
	start_position.x += -50 if randf() < 0.5 else 50
	position = start_position
	modulate.a = 0
	move(target_pos)
	create_tween().tween_property(self,"modulate:a",1,0.4)
	pass


func frame_changed():
	if ally_sprite.animation == "attack" and ally_sprite.frame == 15:
		cause_damage()
	if ally_sprite.animation == "attack" and ally_sprite.frame == 1:
		attack_audio.play()
	pass


func anim_offset():
	match ally_sprite.animation:
		"attack","idle":
			ally_sprite.position = Vector2(0,-40) if ally_sprite.flip_h else Vector2(-5,-40)
		"move":
			ally_sprite.position = Vector2(5,-45) if ally_sprite.flip_h else Vector2(0,-45)
	pass


func _on_reinforce_timer_timeout() -> void:
	die(false)
	pass # Replace with function body.


func die(explosion: bool):
	super(explosion)
	var disappear_tween: Tween = create_tween()
	disappear_tween.tween_property(self,"modulate:a",0,0.5)
	var target_position: Vector2 = position
	target_position.x += 60 if ally_sprite.flip_h else -60
	move_animation(target_position)
	await disappear_tween.finished
	queue_free()
	pass


func _on_aoe_heal_timer_timeout() -> void:
	for body in heal_area.get_overlapping_bodies():
		var ally: Ally = body.owner
		if ally == self: continue
		ally.current_data.heal(heal_data)
		var heal_effect: BuffClass = heal_effect_scene.instantiate()
		ally.buffs.add_child(heal_effect)
	pass # Replace with function body.
