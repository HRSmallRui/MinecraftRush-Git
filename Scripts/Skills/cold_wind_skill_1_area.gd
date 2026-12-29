extends SkillConditionArea2D

@export var skill_damage_list: Array[IntSaver]


func _ready() -> void:
	AudioManager.instance.play_explosion_audio()
	EffectManager.instance.play_smoke_effect(position)
	EffectManager.instance.play_explosion_effect(position,Vector2.ONE,Color.FIREBRICK)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var has_killed: bool = false
	var damage: int = skill_damage_list[skill_level-1].saving_int_value
	for body in get_overlapping_bodies():
		var enemy: Enemy = body.owner
		if enemy.enemy_type < Enemy.EnemyType.Super:
			enemy.sec_kill(true)
			has_killed = true
		else:
			enemy.take_damage(damage,DataProcess.DamageType.ExplodeDamage,0,true,null,true,true)
	var kill_word: String = "秒杀！" if has_killed else "重创！"
	TextEffect.text_effect_show(kill_word,TextEffect.TextEffectType.SecKill,position + Vector2(randf_range(-30,30),randf_range(-30,0)))
	queue_free()
	pass
