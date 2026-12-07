extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var jump_audio: AudioStreamPlayer = $JumpAudio


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click") and !animation_player.is_playing():
		jump()
	pass # Replace with function body.


func jump():
	animation_player.play("jump")
	jump_audio.play()
	Achievement.achieve_complete("SnowmanBaby")
	pass
