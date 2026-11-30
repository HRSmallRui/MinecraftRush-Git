extends Area2D
class_name HideArea

var stop_shooting_block: PropertyBuffBlock = PropertyBuffBlock.new()


func _ready() -> void:
	body_entered.connect(enemy_body_in)
	body_exited.connect(enemy_body_out)
	stop_shooting_block.property_type = PropertyBuff.PropertyType.FarDamageRange
	stop_shooting_block.operation_type = PropertyBuff.OperationType.Multiply
	stop_shooting_block.operation_data = 0
	pass


func enemy_body_in(body: UnitBody):
	var enemy: Enemy = body.owner
	enemy.change_collision_layer(Enemy.CollisionLayerType.EnemyHide)
	enemy.current_data.far_damage_range_buffs.append(stop_shooting_block)
	enemy.current_data.update_far_attack_range()
	pass


func enemy_body_out(body: UnitBody):
	var enemy: Enemy = body.owner
	if enemy != null:
		enemy.change_collision_layer(Enemy.CollisionLayerType.EnemyMove)
		enemy.current_data.far_damage_range_buffs.erase(stop_shooting_block)
		enemy.current_data.update_far_attack_range()
	pass
