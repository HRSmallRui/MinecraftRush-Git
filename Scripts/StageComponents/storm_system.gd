extends Node2D

@export_group("BuffGroup")
@export var tower_lock_buff_scene: PackedScene
@export_group("DataConfig")
@export var waiting_time: float
@export var duration_time: float
@export var freeze_duration: float
@export var appear_list: Array[bool]


@onready var animation_player: AnimationPlayer = $StormLayer/AnimationPlayer
@onready var snow_group: Node2D = $StormLayer/SnowGroup
@onready var storm_audio: AudioStreamPlayer = $StormAudio


func _ready() -> void:
	snow_group.modulate.a = 0
	Stage.instance.wave_summon.connect(on_wave_summon)
	pass


func on_wave_summon(wave_count: int):
	if(appear_list[wave_count-1]):
		await get_tree().create_timer(waiting_time,false).timeout
		storm_audio.play(1)
		create_tween().tween_property(snow_group,"modulate:a",1,0.4)
		await get_tree().create_timer(0.4,false).timeout
		for tower: DefenceTower in Stage.instance.towers.get_children():
			var freeze_buff: TowerLockBuff = tower_lock_buff_scene.instantiate()
			freeze_buff.duration = freeze_duration
			tower.tower_buffs.add_child(freeze_buff)
		if Stage.instance.stage_count == 23:
			fate_sec_kill()
		await get_tree().create_timer(duration_time,false).timeout
		create_tween().tween_property(snow_group,"modulate:a",0,0.4)
	pass


func fate_sec_kill():
	
	pass
