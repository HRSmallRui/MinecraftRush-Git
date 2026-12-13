extends ArcherTower

@export var wolf_scene: PackedScene

@onready var tower_ignore_area: Area2D = $TowerIgnoreArea
@onready var wolf_area: Area2D = $WolfArea
@onready var skill_2_timer: Timer = $Skill2Timer


func fighting_process():
	wolf_process()
	var target_first_list: Array[Node2D]
	for body in tower_area.get_overlapping_bodies():
		target_first_list.append(body)
	for body in tower_ignore_area.get_overlapping_bodies():
		target_first_list.erase(body)
	if target_first_list.is_empty(): return
	super()
	pass


func wolf_process():
	if tower_skill_levels[2] > 0 and skill_2_timer.is_stopped() and wolf_area.has_overlapping_bodies():
		var select_enemy: Enemy
		for body in wolf_area.get_overlapping_bodies():
			var enemy: Enemy = body.owner
			if select_enemy == null:
				select_enemy = enemy
			else:
				select_enemy = enemy if enemy.get_remaining_progress() < select_enemy.get_remaining_progress() else select_enemy
		
		if select_enemy != null:
			var wolf: SummonAlly = wolf_scene.instantiate()
			wolf.position = select_enemy.position
			wolf.level = tower_skill_levels[2]
			Stage.instance.allys.add_child(wolf)
			skill_2_timer.start()
	pass
