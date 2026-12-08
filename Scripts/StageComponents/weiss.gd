extends Node2D

@onready var shining: Sprite2D = $SpriteGroup/Shining
@onready var grey: Sprite2D = $SpriteGroup/Grey
@onready var click_area: Area2D = $SpriteGroup/ClickArea
@onready var kinght_sprite: AnimatedSprite2D = $KinghtSprite
@onready var appear_audio: AudioStreamPlayer = $AppearAudio


func _process(delta: float) -> void:
	shining.rotation_degrees += 200 * delta
	pass


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		click_area.process_mode = Node.PROCESS_MODE_DISABLED
		on_click()
	pass # Replace with function body.


func on_click():
	grey.hide()
	shining.show()
	shining.modulate.a = 0
	appear_audio.play()
	create_tween().tween_property(shining,"modulate:a",1,0.5)
	await get_tree().create_timer(0.6,false).timeout
	var show_tween: Tween = create_tween()
	show_tween.tween_property(kinght_sprite,"self_modulate:a",1,0.5)
	await show_tween.finished
	kinght_sprite.play("stand")
	await kinght_sprite.animation_finished
	Achievement.achieve_complete("WeissSchnee")
	await get_tree().create_timer(0.5,false).timeout
	var disappear_tween: Tween = create_tween()
	disappear_tween.tween_property(kinght_sprite,"self_modulate:a",0,0.5)
	await disappear_tween.finished
	await get_tree().create_timer(0.6,false).timeout
	create_tween().tween_property(self,"modulate:a",0,0.5)
	pass
