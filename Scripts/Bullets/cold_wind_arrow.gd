extends ShooterBullet

@export var passive_slow_buff_scene: PackedScene
@export var passive_freeze_buff_scene: PackedScene


func enemy_take_damage(enemy: Enemy):
	super(enemy)
	if Stage.instance.stage_environment_tags.has("desert"): return
	var freeze_buff_scene: PackedScene = passive_slow_buff_scene
	if RainSystem.instance != null:
		if RainSystem.instance.current_rain_step > RainSystem.RainStep.None and randf() < 0.5: 
			freeze_buff_scene = passive_freeze_buff_scene
	var freeze_buff: BuffClass = freeze_buff_scene.instantiate()
	enemy.buffs.add_child(freeze_buff)
	pass
