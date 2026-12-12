extends BuyingSoldierTower

@export var skill2_range_list: Array[int]
@export var warming_buff_scene: PackedScene
@export var fire_particle_amount_list: Array[int]
@export var fire_scale_list: Array[float]

@onready var tower_buff_area: Area2D = $TowerBuffArea
@onready var fire_particle: GPUParticles2D = $TowerSprite/FireParticle
@onready var fire: Node2D = $TowerSprite/Fire

var current_warming_level: int = 1


func _ready() -> void:
	super()
	tower_area.show()
	pass


func tower_skill_level_up(skill_id: int, skill_level: int):
	super(skill_id,skill_level)
	if skill_id == 1 and skill_level > 0:
		start_tower_range = skill2_range_list[skill_level-1]
		update_tower_range()
		fire.scale = Vector2.ONE * fire_scale_list[skill_level]
	if skill_id == 0:
		current_warming_level = skill_level+1
		fire_particle.amount = fire_particle_amount_list[skill_level]
	pass


func _on_shot_timer_timeout() -> void:
	for area in tower_buff_area.get_overlapping_areas():
		var tower: DefenceTower = area.owner
		tower.tower_buff_tag_level_list["SnowWarming"] = current_warming_level
	for body in tower_area.get_overlapping_bodies():
		var ally: Ally = body.owner
		var warming_buff: BuffClass = warming_buff_scene.instantiate()
		warming_buff.buff_level = current_warming_level
		ally.buffs.add_child(warming_buff)
	pass # Replace with function body.


func _process(delta: float) -> void:
	super(delta)
	tower_buff_area.scale = tower_area.scale
	pass
