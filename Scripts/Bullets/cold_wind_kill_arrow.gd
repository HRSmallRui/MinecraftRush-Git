extends PercentageDamageBullet

@export var normaled_kill_rate_list: Array[FloatSaver]
@export var mini_boss_kill_rate_list: Array[FloatSaver]


func enemy_take_damage(enemy: Enemy):
	normal_damaged = enemy.enemy_type == Enemy.EnemyType.Boss
	if enemy.enemy_type == Enemy.EnemyType.MiniBoss:
		percentage_rate = mini_boss_kill_rate_list[special_skill_level-1].saving_float_value
	elif enemy.enemy_type <= Enemy.EnemyType.Super:
		percentage_rate = normaled_kill_rate_list[special_skill_level-1].saving_float_value
	super(enemy)
	pass


func after_attack_process(unit: Node2D):
	if unit == null: return
	if unit is Enemy:
		var show_text: String = "重创！"
		TextEffect.text_effect_show(show_text,TextEffect.TextEffectType.Magic,unit.hurt_box.global_position + \
		Vector2(randf_range(-20,20),randf_range(-20,5)))
	pass
