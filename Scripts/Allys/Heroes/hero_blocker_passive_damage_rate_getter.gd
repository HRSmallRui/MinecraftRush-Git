extends Node
class_name HeroBlockerPassiveDamageRateGetter

static var instance:HeroBlockerPassiveDamageRateGetter

@export var damage_rate_list: Array[float]


func get_damage_rate(enemy_count: int) -> float:
	return damage_rate_list[clampi(enemy_count,0,damage_rate_list.size()-1)]


func _init() -> void:
	instance = self
	pass
