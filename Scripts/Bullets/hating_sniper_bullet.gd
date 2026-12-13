extends ShooterBullet

@export var lightning_effect_scene: PackedScene
@export var snow_lightning_rate_list: Array[FloatSaver]

@onready var snow_lightning_area: Area2D = $SnowLightningArea


func enemy_take_damage(enemy: Enemy):
	super(enemy)
	if special_skill_level > 0 and SnowWeatherSystem.instance != null:
		if SnowWeatherSystem.instance.current_step > SnowWeatherSystem.SnowStep.None:
			var next_damage: int = damage * snow_lightning_rate_list[SnowWeatherSystem.instance.current_step-1].saving_float_value
			for body in snow_lightning_area.get_overlapping_bodies():
				var now_enemy: Enemy = body.owner
				now_enemy.take_damage(next_damage,DataProcess.DamageType.ExplodeDamage,0,false,null,false,true,true)
			var effect: Node2D = lightning_effect_scene.instantiate()
			effect.position = position
			Stage.instance.bullets.add_child(effect)
	pass
