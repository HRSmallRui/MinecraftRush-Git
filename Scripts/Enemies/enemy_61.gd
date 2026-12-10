extends Enemy

@export var freeze_dot_debuff_scene: PackedScene
@export var after_enemy_scene: PackedScene

@onready var skeleton_explosion_audio: AudioStreamPlayer = $SkeletonExplosionAudio


func anim_offset():
	match enemy_sprite.animation:
		"idle","attack":
			enemy_sprite.position = Vector2(-5,-125) if enemy_sprite.flip_h else Vector2(5,-125)
		"move_back":
			enemy_sprite.position = Vector2(0,-90) if enemy_sprite.flip_h else Vector2(5,-90)
		"move_front":
			enemy_sprite.position = Vector2(0,-95)
		"move_normal":
			enemy_sprite.position = Vector2(-15,-95) if enemy_sprite.flip_h else Vector2(15,-95)
	pass


func frame_changed():
	if enemy_sprite.animation == "attack" and enemy_sprite.frame == 14:
		normal_damage_attack()
	pass


func on_normal_attack_hit(target_ally: Ally):
	var freeze_debuff: DotBuff = freeze_dot_debuff_scene.instantiate()
	target_ally.buffs.add_child(freeze_debuff)
	pass


func die(explosion: bool = false):
	super(explosion)
	hide()
	if !explosion:
		EffectManager.instance.play_explosion_effect(hurt_box.global_position)
		if not Stage.instance.is_win:
			var after_enemy: Enemy = after_enemy_scene.instantiate()
			get_parent().add_child(after_enemy)
			after_enemy.progress = progress
	pass


func dead_body_explosion_audio_play():
	skeleton_explosion_audio.play()
	pass
