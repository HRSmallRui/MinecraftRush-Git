extends Control
class_name ToolBoxUI

signal tower_build_request(tower_scene_path: String, tower_name: String,
tower_texture: Texture2D, tower_skill_limit_list: Array[int], tower_skill_name_list: Array[String])

enum TowerType{
	Archers,
	Barracks,
	Magics,
	Bombards,
	Others,
	Desktop
}

@export var type_text_list: Array[String]
@export var tower_sav_button_scene: PackedScene

@onready var button_container: VBoxContainer = $ButtonContainer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var panel_container: PanelContainer = $PanelContainer
@onready var type_label: Label = $PanelContainer/MarginContainer2/TypeLabel

@onready var archer_group: ScrollContainer = $PanelContainer/MarginContainer/ArcherGroup
@onready var barrack_group: ScrollContainer = $PanelContainer/MarginContainer/BarrackGroup
@onready var magic_group: ScrollContainer = $PanelContainer/MarginContainer/MagicGroup
@onready var bombard_group: ScrollContainer = $PanelContainer/MarginContainer/BombardGroup
@onready var other_group: ScrollContainer = $PanelContainer/MarginContainer/OtherGroup
@onready var desktop_group: ScrollContainer = $PanelContainer/MarginContainer/DesktopGroup
@onready var desktop_v_box_container: VBoxContainer = $PanelContainer/MarginContainer/DesktopGroup/VBoxContainer/DesktopVBoxContainer

var enter_status: bool
var digital_fighting_saver: DigitalFightingSaver


func _ready() -> void:
	panel_container.hide()
	button_container.hide()
	update_slot_visible(TowerType.Archers)
	digital_fighting_saver = DigitalFightingSaver.get_digital_fighting_saver()
	loading_tower_savs()
	pass


func _on_crafting_table_button_pressed() -> void:
	if enter_status:
		animation_player.play_backwards("enter")
		button_container.hide()
		#panel_container.hide()
		Stage.instance.can_control = true
	else:
		animation_player.play("enter")
		button_container.show()
		panel_container.show()
		Stage.instance.can_control = false
	enter_status = ! enter_status
	pass # Replace with function body.


func _input(event: InputEvent) -> void:
	if event.is_action_released("escape") and enter_status:
		_on_crafting_table_button_pressed()
	pass


func _on_archer_button_pressed() -> void:
	update_slot_visible(TowerType.Archers)
	pass # Replace with function body.


func _on_barrack_button_pressed() -> void:
	update_slot_visible(TowerType.Barracks)
	pass # Replace with function body.


func _on_magic_button_pressed() -> void:
	update_slot_visible(TowerType.Magics)
	pass # Replace with function body.


func _on_bombard_button_pressed() -> void:
	update_slot_visible(TowerType.Bombards)
	pass # Replace with function body.


func _on_buying_button_pressed() -> void:
	update_slot_visible(TowerType.Others)
	pass # Replace with function body.


func update_slot_visible(current_type: TowerType):
	type_label.text = type_text_list[current_type]
	archer_group.visible = current_type == TowerType.Archers
	barrack_group.visible = current_type == TowerType.Barracks
	magic_group.visible = current_type == TowerType.Magics
	bombard_group.visible = current_type == TowerType.Bombards
	other_group.visible = current_type == TowerType.Others
	desktop_group.visible = current_type == TowerType.Desktop
	pass


func _on_desktop_button_pressed() -> void:
	update_slot_visible(TowerType.Desktop)
	pass # Replace with function body.


func loading_tower_savs():
	for point_saver in digital_fighting_saver.tower_group_saver_list:
		var tower_sav_button: DigitalFightingTowerSavButton = tower_sav_button_scene.instantiate()
		tower_sav_button.linked_digital_saver = digital_fighting_saver
		tower_sav_button.linked_sav = point_saver
		desktop_v_box_container.add_child(tower_sav_button)
	pass


func _on_save_button_pressed() -> void:
	var sav_block: DigitalFightingTowerSavBlock = DigitalFightingTowerSavBlock.new()
	for tower: DefenceTower in Stage.instance.towers.get_children():
		var tower_sav_block: TowerSavBlock = TowerSavBlock.new()
		tower_sav_block.tower_type = tower.tower_type
		tower_sav_block.tower_id = tower.tower_id
		tower_sav_block.tower_position = tower.position
		tower_sav_block.tower_skill_levels = tower.tower_skill_levels.duplicate()
		sav_block.check_saver_list.append(tower_sav_block)

	
	sav_block.time_string = Time.get_datetime_string_from_system()
	digital_fighting_saver.tower_group_saver_list.append(sav_block)
	
	DigitalFightingSaver.save_digital_fighting_saver(digital_fighting_saver)
	var tower_sav_button: DigitalFightingTowerSavButton = tower_sav_button_scene.instantiate()
	tower_sav_button.linked_digital_saver = digital_fighting_saver
	tower_sav_button.linked_sav = sav_block
	desktop_v_box_container.add_child(tower_sav_button)
	pass # Replace with function body.
