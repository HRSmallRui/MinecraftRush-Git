extends Stage

@export var stage_map_image_step2: Texture2D
@export var snow_tip_button_scene: PackedScene

@onready var based_sprite_2: Sprite2D = $Background/BasedSprite2
@onready var based_sprite: Sprite2D = $Background/BasedSprite
@onready var normal_house: Sprite2D = $Background/NormalHouse
@onready var snow_house: Sprite2D = $Background/SnowHouse
@onready var snow_tree_mask_1: Sprite2D = $Background/SnowTreeMask1
@onready var snow_tree_mask_2: Sprite2D = $Background/SnowTreeMask2
@onready var normal_tree_mask_1: Sprite2D = $Background/NormalTreeMask1
@onready var normal_tree_mask_2: Sprite2D = $Background/NormalTreeMask2


func wave_tip(wave_count: int):
	match wave_count:
		5:
			var snow_tip_button: TipButton = snow_tip_button_scene.instantiate()
			tips_container.add_child(snow_tip_button)
			await get_tree().create_timer(6,false).timeout
			change_scene_view()
	pass


func change_scene_view():
	based_sprite.hide()
	based_sprite_2.show()
	normal_house.hide()
	snow_house.show()
	normal_tree_mask_1.hide()
	normal_tree_mask_1.hide()
	snow_tree_mask_1.show()
	snow_tree_mask_2.show()
	
	for tower:DefenceTower in towers.get_children():
		tower.update_based_skin(DefenceTower.BasedSkin.Snow)
	
	stage_map.map_image = stage_map_image_step2
	stage_map.update_map_image()
	pass
