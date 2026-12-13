extends ArcherTower

@onready var tower_ignore_area: Area2D = $TowerIgnoreArea


func fighting_process():
	var target_first_list: Array[Node2D]
	for body in tower_area.get_overlapping_bodies():
		target_first_list.append(body)
	for body in tower_ignore_area.get_overlapping_bodies():
		target_first_list.erase(body)
	if target_first_list.is_empty(): return
	super()
	pass
