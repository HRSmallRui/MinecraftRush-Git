extends Button
class_name DigitalFightingTowerSavButton

var linked_sav: DigitalFightingTowerSavBlock
var linked_digital_saver: DigitalFightingSaver


func _ready() -> void:
	text = "存档 " + linked_sav.time_string
	pass


func _on_delete_button_pressed() -> void:
	linked_digital_saver.tower_group_saver_list.erase(linked_sav)
	queue_free()
	pass # Replace with function body.


func _pressed() -> void:
	Stage.instance.on_tower_sav_block_entered(linked_sav.check_saver_list)
	pass
