extends PercentageDamageBullet

@export var super_percentage_list: Array[FloatSaver]
@export var miniboss_percentage_list: Array[FloatSaver]
@export var boss_percentage_list: Array[FloatSaver]


func after_attack_process(unit: Node2D):
	super(unit)
	if unit == null: return
	if unit is Enemy:
		TextEffect.text_effect_show("重创！",TextEffect.TextEffectType.SecKill,position + Vector2(0,-10))
	
	pass


func enemy_take_damage(enemy: Enemy):
	if enemy.enemy_type == Enemy.EnemyType.Boss:
		percentage_rate = boss_percentage_list[special_skill_level-1].saving_float_value
		normal_damaged = true
	elif enemy.enemy_type == Enemy.EnemyType.MiniBoss:
		percentage_rate = miniboss_percentage_list[special_skill_level-1].saving_float_value
	elif enemy.enemy_type == Enemy.EnemyType.Super:
		percentage_rate = super_percentage_list[special_skill_level-1].saving_float_value
	else:
		enemy.sec_kill(true)
	super(enemy)
	pass
