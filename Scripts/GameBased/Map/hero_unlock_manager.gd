extends Node

@export_group("LinkedComponent")
@export var tip_icon:Sprite2D
@export var hero_head_sprite: Sprite2D
@export_group("")
@export var hero_head_tex_list: Array[Texture2D]
@export var hero_sav_block_list: Array[HeroSavBlock]
@export var hero_unlock_level_count_list: Array[int]

var current_sav: GameSaver


func _ready() -> void:
	current_sav = Map.instance.current_sav
	Map.instance.update_select_hero.connect(update_select_hero)
	hero_head_sprite.texture = hero_head_tex_list[current_sav.select_hero_id]
	update_hero_sav()
	update_unlock_hero()
	tip_icon.visible = current_sav.new_hero_unlock
	Global.sav_game_sav(current_sav)
	pass


func update_select_hero(select_id:int):
	hero_head_sprite.texture = hero_head_tex_list[select_id]
	pass


func update_hero_sav():
	if hero_sav_block_list.size() > current_sav.hero_sav.size():
		for i in hero_sav_block_list.size()-current_sav.hero_sav.size():
			var new_hero_block: HeroSavBlock = hero_sav_block_list[i+current_sav.hero_sav.size()]
			current_sav.hero_sav.append(new_hero_block)
		
	pass


func update_unlock_hero():
	for i in current_sav.hero_sav.size():
		var hero_sav_block: HeroSavBlock = current_sav.hero_sav[i]
		if hero_sav_block.unlocked: continue
		var unlocked_level: int = hero_unlock_level_count_list[i]
		if current_sav.level_sav.has(unlocked_level):
			if current_sav.level_sav[unlocked_level][1] != 0:
				hero_sav_block.unlocked = true
				current_sav.new_hero_unlock = true
	pass
