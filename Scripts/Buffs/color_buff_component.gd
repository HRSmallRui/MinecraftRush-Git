extends Node2D

@export var linked_buff: BuffClass
@export var buff_color: Color = Color.WHITE


func _enter_tree() -> void:
	var unit = linked_buff.get_parent().get_parent().get_parent()
	unit.current_data.sprite_color_list.append(buff_color)
	unit.current_data.update_unit_color()
	pass


func _exit_tree() -> void:
	var unit = linked_buff.get_parent().get_parent().get_parent()
	unit.current_data.sprite_color_list.erase(buff_color)
	unit.current_data.update_unit_color()
	pass # Replace with function body.
