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
@onready var eye: Node2D = $StormLayer/Eye
@onready var tip_panel: PanelContainer = $StormLayer/TipPanel
@onready var eye_animation_player: AnimationPlayer = $StormLayer/EyeAnimationPlayer
@onready var snow_storm_death: AudioStreamPlayer = $SnowStormDeath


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
	await get_tree().create_timer(duration_time/2,false).timeout
	var has_killed: bool
	for ally: Ally in Stage.instance.allys.get_children():
		if ally == null: continue
		if ally.get_groups().has("god"): continue
		if ally.get_groups().has("no_live") or ally.get_groups().has("robot"): continue
		var kill_possible: float = 0.25 if ally.ally_type == Ally.AllyType.Heroes else 0.75
		if ally.get_groups().has("snow") or ally.get_groups().has("warming"): kill_possible /= 2
		if randf() < kill_possible:
			ally.sec_kill(false)
			has_killed = true
	
	await get_tree().create_timer(0.5,false).timeout
	eye_animation_player.play("open_eyes")
	snow_storm_death.play()
	pass
