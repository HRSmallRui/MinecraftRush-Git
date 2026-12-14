extends MagicBall

@export var slow_buff_scene: PackedScene


func enemy_take_damage(enemy: Enemy):
	super(enemy)
	var slow_buff: PropertyBuff = slow_buff_scene.instantiate()
	enemy.buffs.add_child(slow_buff)
	pass
