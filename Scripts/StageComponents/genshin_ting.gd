extends Node2D

@export var random_texture_list: Array[Texture2D]

@onready var lightning_sprite: Sprite2D = $LightningSprite
@onready var lightning_hit: Sprite2D = $LightningHit
@onready var ting_lightning_sprite: Sprite2D = $TingSprite/TingLightningSprite
@onready var kill_area: Area2D = $KillArea
@onready var earth_effect: Sprite2D = $EarthEffect


func _on_shot_timer_timeout() -> void:
	lightning_hit.rotation_degrees = randf_range(0,360)
	lightning_sprite.rotation_degrees = randf_range(0,360)
	ting_lightning_sprite.rotation_degrees = randf_range(0,360)
	
	var list: Array[Texture2D] = random_texture_list.duplicate()
	list.erase(lightning_sprite.texture)
	lightning_sprite.texture = list.pick_random()
	list = random_texture_list.duplicate()
	list.erase(ting_lightning_sprite.texture)
	ting_lightning_sprite.texture = list.pick_random()
	
	pass # Replace with function body.


func on_ting_hit():
	AudioManager.instance.play_explosion_audio()
	EffectManager.instance.play_explosion_effect(position,Vector2.ONE*2)
	EffectManager.instance.play_smoke_effect(position,Vector2.ONE*2)
	Stage.instance.stage_camera.shake(10)
	for body in kill_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		if enemy.enemy_type < Enemy.EnemyType.Boss:
			enemy.sec_kill(true)
			Achievement.achieve_complete("GenshinEye")
	pass


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	var disappear_tween: Tween = create_tween()
	disappear_tween.tween_property(earth_effect,"modulate:a",0,0.4)
	await disappear_tween.finished
	queue_free()
	pass # Replace with function body.
