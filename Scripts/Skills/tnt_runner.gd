extends SkillConditionArea2D

@export var move_speed: float
@export var explosion_damage_list: Array[DamageBlock]
@export var dizness_buff_scene: PackedScene
@export var dizness_duration: float

@onready var moving_timer: Timer = $MovingTimer
@onready var unit_sprite: AnimatedSprite2D = $UnitSprite
@onready var monitor_area: Area2D = $MonitorArea

var linked_curve: Curve2D
var current_progress: float


func _ready() -> void:
	await get_tree().process_frame
	linked_curve = Stage.instance.get_closest_enemy_path(global_position).curve
	current_progress = linked_curve.get_closest_offset(global_position)
	moving_timer.start()
	pass


func explosion():
	var damage_block: DamageBlock = explosion_damage_list[skill_level-1]
	monitor_area.collision_layer = 0
	hide()
	EffectManager.instance.play_explosion_effect(global_position)
	EffectManager.instance.play_smoke_effect(global_position)
	AudioManager.instance.play_explosion_audio()
	var enemy_damaged_list: Array[Enemy]
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		enemy_damaged_list.append(enemy)
	var damage_rate: float = HeroBlockerPassiveDamageRateGetter.instance.get_damage_rate(enemy_damaged_list.size())
	for enemy in enemy_damaged_list:
		var damage: int = damage_block.get_damage() * damage_rate
		enemy.take_damage(damage,DataProcess.DamageType.ExplodeDamage,0,false,null,true,true)
		var dizness_buff: DiznessBuff = dizness_buff_scene.instantiate()
		dizness_buff.duration = dizness_duration
		dizness_buff.buff_tag = "blocker_tnt_dizness"
		enemy.buffs.add_child(dizness_buff)
	
	var show_text: String
	match randi_range(0,1):
		0: show_text = "轰！"
		1: show_text = "砰！"
	TextEffect.text_effect_show(show_text,TextEffect.TextEffectType.Bombard,position + Vector2(0,-40))
	
	queue_free()
	pass


func _on_monitor_area_area_entered(area: Area2D) -> void:
	explosion()
	pass # Replace with function body.


func _process(delta: float) -> void:
	var last_position: Vector2 = position
	current_progress -= delta * UnitData.speed_unit * move_speed
	position = linked_curve.sample_baked(current_progress)
	var delta_pos: Vector2 = position - last_position
	unit_sprite.flip_h = delta_pos.x < 0
	pass


func _on_moving_timer_timeout() -> void:
	explosion()
	pass # Replace with function body.
