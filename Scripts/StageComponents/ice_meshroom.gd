extends Node2D

@export var monitor_area: Area2D
@export var freeze_buff_scene: PackedScene

@onready var ice_meshroom_audio: AudioStreamPlayer = $IceMeshroomAudio
@onready var click_area: Area2D = $ClickArea


func _on_click_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		click_area.process_mode = Node.PROCESS_MODE_DISABLED
		ice_meshroom_audio.play()
		var has_frozen: bool = false
		hide()
		EffectManager.instance.play_explosion_effect(position,Vector2.ONE,Color(0.5,0.8,1,1),)
		for body in monitor_area.get_overlapping_areas():
			var enemy: Enemy = body.owner
			var freeze_buff: PropertyBuff = freeze_buff_scene.instantiate()
			enemy.buffs.add_child(freeze_buff)
			has_frozen = true
		if has_frozen:
			Achievement.achieve_complete("PVZIceMeshroom")
	pass # Replace with function body.
