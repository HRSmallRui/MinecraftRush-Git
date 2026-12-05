extends Resource
class_name TowerSavBlock

@export var tower_type: DefenceTower.TowerType
@export var tower_id: int
@export var tower_skill_levels: Array[int]
@export var tower_position: Vector2


func get_tower_loading_path() -> String:
	match tower_type:
		DefenceTower.TowerType.Archer:
			return Global.archer_loading_path_list[tower_id]
		DefenceTower.TowerType.Barrack:
			return Global.barrack_loading_path_list[tower_id]
		DefenceTower.TowerType.Magic:
			return Global.magic_loading_path_list[tower_id]
		DefenceTower.TowerType.Bombard:
			return Global.bombard_loading_path_list[tower_id]
		DefenceTower.TowerType.Other:
			return Global.other_loading_path_list[tower_id]
		_:
			return ""
