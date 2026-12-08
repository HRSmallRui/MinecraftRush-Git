extends Node2D

@export var linked_buff: BuffClass
@export var buff_color: Color = Color.WHITE


func _ready() -> void:
	await get_tree().process_frame
	linked_buff.data_owner.sprite_color_list.append(buff_color)
	linked_buff.data_owner.update_unit_color()
	pass


func _on_tree_exiting() -> void:
	linked_buff.data_owner.sprite_color_list.erase(buff_color)
	linked_buff.data_owner.update_unit_color()
	pass # Replace with function body.
