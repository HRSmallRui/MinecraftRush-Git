extends Node2D

@export var water_color: Color

@onready var fish_sprite: AnimatedSprite2D = $FishSprite
@onready var click_area: Area2D = $ClickArea


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		click_area.process_mode = Node.PROCESS_MODE_DISABLED
		fish_sprite.show()
		fish_sprite.play("jump")
		EffectManager.instance.play_block_effect(fish_sprite.global_position,Vector2.ONE,water_color,1)
		AudioManager.instance.play_water_audio()
		await fish_sprite.animation_finished
		fish_sprite.hide()
		Achievement.achieve_complete("GenshinFish")
	pass # Replace with function body.


func _on_fish_sprite_frame_changed() -> void:
	if fish_sprite.frame == 12:
		EffectManager.instance.play_block_effect(fish_sprite.global_position,Vector2.ONE,water_color,1)
		AudioManager.instance.play_water_audio()
	pass # Replace with function body.
