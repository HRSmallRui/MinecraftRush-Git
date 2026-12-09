extends ShooterBullet

@export var freeze_dot_buff_scene: PackedScene


func ally_take_damage(ally: Ally):
	super(ally)
	var buff: DotBuff = freeze_dot_buff_scene.instantiate()
	ally.buffs.add_child(buff)
	pass
