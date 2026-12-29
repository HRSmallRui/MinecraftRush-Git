extends SkillConditionArea2D

@export var explosion_damage_list: Array[int]
@export var dizness_duration: float
@export var dizness_buff_scene: PackedScene

@onready var nuclear: Sprite2D = $Nuclear
@onready var missile_release_audio: AudioStreamPlayer = $MissileReleaseAudio
@onready var explosion_audio: AudioStreamPlayer = $ExplosionAudio
@onready var animation_player: AnimationPlayer = $ExplosionLayer/AnimationPlayer
@onready var dust: Sprite2D = $Dust


func _ready() -> void:
	dust.hide()
	var explosion_damage: int = explosion_damage_list[skill_level]
	missile_release_audio.play(0.15)
	var move_tween: Tween = create_tween()
	move_tween.tween_property(nuclear,"position",Vector2.ZERO,0.3)
	await move_tween.finished
	nuclear.hide()
	dust.show()
	explosion_audio.play()
	animation_player.play("explosion")
	create_tween().tween_property(dust,"modulate:a",0,2)
	
	for i in 48:
		var summon_pos: Vector2 = get_random_pos() + position
		EffectManager.instance.play_explosion_effect(summon_pos)
		EffectManager.instance.play_smoke_effect(summon_pos)
	
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		var dizness_buff: DiznessBuff = dizness_buff_scene.instantiate()
		dizness_buff.duration = dizness_duration
		dizness_buff.buff_tag = "blocker_nuclear_dizness"
		enemy.buffs.add_child(dizness_buff)
		enemy.take_damage(explosion_damage,DataProcess.DamageType.ExplodeDamage,0,false,null,true,true)
	await get_tree().create_timer(2,false).timeout
	queue_free()
	pass


func get_random_pos() -> Vector2:
	var direction: Vector2 = Vector2(randf_range(-1,1),randf_range(-1,1)).normalized()
	direction.y *= 0.7
	direction *= randf_range(0,447)
	return direction
