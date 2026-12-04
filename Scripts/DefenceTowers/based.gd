@tool
extends Node2D

@export var tower: DefenceTower

@onready var based_sprite: Sprite2D = $BasedSprite
@onready var based_sprite_select: Sprite2D = $BasedSpriteSelect


func _ready() -> void:
	update_based_skin(tower.based_skin)
	if not Engine.is_editor_hint():
		tower.tower_skin_changed.connect(update_based_skin)
	pass


func select():
	based_sprite.hide()
	based_sprite_select.show()
	pass


func select_cancel():
	based_sprite.show()
	based_sprite_select.hide()
	pass


func update_based_skin(based_skin_type: DefenceTower.BasedSkin):
	var load_path: String = "res://Assets/Images/DefenceTowers/Based/"
	if based_skin_type == DefenceTower.BasedSkin.Royal: load_path += "royal-"
	elif based_skin_type == DefenceTower.BasedSkin.Jungle: load_path += "jungle-"
	elif based_skin_type == DefenceTower.BasedSkin.Desert: load_path += "desert-"
	elif based_skin_type == DefenceTower.BasedSkin.Rising: load_path += "rising-"
	elif based_skin_type == DefenceTower.BasedSkin.Mountain: load_path += "mountain-"
	elif based_skin_type == DefenceTower.BasedSkin.Swamp: load_path += "swamp-"
	elif based_skin_type == DefenceTower.BasedSkin.Snow: load_path += "snow-"
	elif based_skin_type == DefenceTower.BasedSkin.Snow2: load_path += "snow2-"
	
	if tower.tower_type == DefenceTower.TowerType.Based: load_path += "tower"
	else: load_path += "build"
	
	based_sprite.texture = load(load_path + ".png")
	based_sprite_select.texture = load(load_path + "-select.png")
	pass
