extends Node2D

@export var linked_buff: TowerBuff
@export var tower_color_modulate: Color = Color.WHITE

var tower: DefenceTower


func _enter_tree() -> void:
	if tower == null:
		tower = get_parent().get_parent().get_parent()
	tower.tower_modulate_color_list.append(tower_color_modulate)
	tower.update_tower_color_modulate()
	pass


func _exit_tree() -> void:
	tower.tower_modulate_color_list.erase(tower_color_modulate)
	tower.update_tower_color_modulate()
	pass
