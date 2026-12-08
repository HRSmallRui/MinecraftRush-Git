extends Node2D

@export var goat_tag: String

@onready var break_audio: AudioStreamPlayer = $BreakAudio
@onready var wood_audio: AudioStreamPlayer = $Wood
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		break_audio.play()
		EffectManager.instance.play_block_effect(position,Vector2.ONE,Color(0.8,1,1,0.5),1)
		hide()
		animation_player.stop()
		wood_audio.stop()
		on_click()
		
		await break_audio.finished
		queue_free()
	pass # Replace with function body.


func on_click():
	var temp = Achievement.get_achieve_temp()
	if !temp.has(goat_tag): temp.append(goat_tag)
	if temp.has("stage21") and temp.has("stage22") and temp.has("stage23"):
		Achievement.achieve_complete("RE8WoodGoat")
	Global.sav_game_sav(Stage.instance.stage_sav)
	pass
