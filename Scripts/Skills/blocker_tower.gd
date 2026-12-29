extends SkillConditionArea2D

@export var skill_duration_list: Array[FloatSaver]
@export var slow_buff_scene: PackedScene
@export var shell_scene: PackedScene
@export var shell_damage: DamageBlock

@onready var duration_timer: Timer = $DurationTimer
@onready var attack_timer: Timer = $AttackTimer
@onready var slow_down_area: Area2D = $SlowDownArea
@onready var shooter: AnimatedSprite2D = $ShooterNode/Shooter
@onready var tnt_marker: Marker2D = $ShooterNode/TNTMarker
@onready var shooter_node: Node2D = $ShooterNode

var last_target: Enemy


func _ready() -> void:
	duration_timer.wait_time = skill_duration_list[skill_level-1].saving_float_value
	duration_timer.start()
	shooter.frame_changed.connect(_on_shooter_frame_changed)
	pass


func _on_duration_timer_timeout() -> void:
	queue_free()
	EffectManager.instance.play_explosion_effect(position)
	AudioManager.instance.play_explosion_audio()
	EffectManager.instance.play_smoke_effect(position)
	pass # Replace with function body.


func _on_logic_timer_timeout() -> void:
	slow_buff_process()
	if attack_timer.is_stopped() and has_overlapping_bodies():
		var enemy: Enemy = get_overlapping_bodies().pick_random().owner
		last_target = enemy
		shooter.play("shoot")
		attack_timer.start()
		shooter_node.scale.x = -1 if enemy.position.x < position.x else 1
	pass # Replace with function body.


func slow_buff_process():
	for body in slow_down_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		var slow_buff: PropertyBuff = slow_buff_scene.instantiate()
		enemy.buffs.add_child(slow_buff)
	pass


func _on_shooter_frame_changed() -> void:
	if shooter.animation == "shoot" and shooter.frame == 27:
		if last_target != null:
			var shell: Shell = shell_scene.instantiate()
			shell.position = tnt_marker.global_position
			shell.target_position = last_target.global_position
			shell.damage = shell_damage.damage_high
			shell.low_damage = shell_damage.damage_low
			Stage.instance.bullets.add_child(shell)
	pass # Replace with function body.
