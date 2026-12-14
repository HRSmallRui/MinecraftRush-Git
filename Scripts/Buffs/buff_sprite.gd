extends Sprite2D

@export var linked_buff: BuffClass

var hurt_box: HurtBox


func _ready() -> void:
	hide()
	await get_tree().process_frame
	var unit: Node2D = linked_buff.get_parent().get_parent().get_parent()
	if unit is Enemy:
		hurt_box = unit.hurt_box
		set_process(true)
	elif unit is Ally:
		hurt_box = unit.hurt_box
		set_process(true)
	else:
		set_process(false)
	show()
	pass


func _process(delta: float) -> void:
	if hurt_box != null:
		global_position = hurt_box.global_position
	pass
