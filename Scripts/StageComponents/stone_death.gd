extends Node2D

@onready var stone_snow_disappear: AudioStreamPlayer = $StoneSnowDisappear
@onready var snow_sprite: Sprite2D = $SnowSprite
@onready var click_area: Area2D = $ClickArea


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		click_area.process_mode = Node.PROCESS_MODE_DISABLED
		stone_snow_disappear.play()
		create_tween().tween_property(snow_sprite,"modulate:a",0,0.4)
		Achievement.achieve_complete("GenshinDeath")
	pass # Replace with function body.
