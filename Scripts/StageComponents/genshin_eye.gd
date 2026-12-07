extends Node2D

@export var random_texture_list: Array[Texture2D]
@export var genshin_ting_scene: PackedScene

@onready var monitor_area: Area2D = $MonitorArea
@onready var lightning_sprite: Sprite2D = $LightningSprite
@onready var click_area: Area2D = $ClickArea
@onready var electro_audio: AudioStreamPlayer = $ElectroAudio


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		click_area.process_mode = Node.PROCESS_MODE_DISABLED
		on_click()
	pass # Replace with function body.


func _on_shot_timer_timeout() -> void:
	var list: Array[Texture2D] = random_texture_list.duplicate()
	list.erase(lightning_sprite.texture)
	lightning_sprite.texture = list.pick_random()
	lightning_sprite.rotation_degrees = randf_range(0,360)
	pass # Replace with function body.


func on_click():
	lightning_sprite.show()
	electro_audio.play()
	var ting: Node2D = genshin_ting_scene.instantiate()
	if monitor_area.has_overlapping_bodies():
		ting.position = monitor_area.get_overlapping_bodies().pick_random().owner.position
	else:
		var random_pos: Vector2 = Vector2(randf_range(-300,300),randf_range(-200,200)) + position
		ting.position = Stage.instance.get_closest_enemy_path(random_pos).curve.get_closest_point(random_pos)
	Stage.instance.bullets.add_child(ting)
	await get_tree().create_timer(1.8,false).timeout
	lightning_sprite.hide()
	electro_audio.stop()
	pass
