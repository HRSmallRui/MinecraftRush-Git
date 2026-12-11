extends Node

@export var particle_speed_list: Array[float]

@onready var small_particle: GPUParticles2D = $"../CanvasLayer/SmallParticle"
@onready var medium_particle: GPUParticles2D = $"../CanvasLayer/MediumParticle"
@onready var big_particle: GPUParticles2D = $"../CanvasLayer/BigParticle"
@onready var super_particle: GPUParticles2D = $"../CanvasLayer/SuperParticle"


func _process(delta: float) -> void:
	small_particle.speed_scale = 0 if get_tree().paused else particle_speed_list[0]
	medium_particle.speed_scale = 0 if get_tree().paused else particle_speed_list[1]
	big_particle.speed_scale = 0 if get_tree().paused else particle_speed_list[2]
	super_particle.speed_scale = 0 if get_tree().paused else particle_speed_list[3]
	pass
