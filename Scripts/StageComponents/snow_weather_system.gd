extends Node2D
class_name SnowWeatherSystem

static var instance: SnowWeatherSystem

enum SnowStep
{
	None,
	Small,
	Medium,
	Big,
	Super
}

@export var start_step: SnowStep
@export var gradient_offset_list: Array[float]
@export var dark_energy_list: Array[float]

@onready var small_particle: GPUParticles2D = $CanvasLayer/SmallParticle
@onready var medium_particle: GPUParticles2D = $CanvasLayer/MediumParticle
@onready var big_particle: GPUParticles2D = $CanvasLayer/BigParticle
@onready var super_particle: GPUParticles2D = $CanvasLayer/SuperParticle
@onready var dark_light: PointLight2D = $DarkLight
@onready var view: Sprite2D = $CanvasLayer/View

var current_step: SnowStep
var linked_gradient: Gradient


func _init() -> void:
	instance = self
	pass


func _ready() -> void:
	small_particle.emitting = false
	medium_particle.emitting = false
	big_particle.emitting = false
	super_particle.emitting = false
	current_step = start_step
	var gradient_texture: GradientTexture2D = view.texture
	linked_gradient = gradient_texture.gradient
	weather_initialize()
	pass


func weather_initialize():
	update_particle_emitting()
	linked_gradient.offsets[0] = gradient_offset_list[current_step]
	dark_light.energy = dark_energy_list[current_step]
	Stage.instance.is_dark_time = current_step > SnowStep.None
	pass


func update_particle_emitting():
	small_particle.emitting = current_step == SnowStep.Small
	medium_particle.emitting = current_step == SnowStep.Medium
	big_particle.emitting = current_step == SnowStep.Big
	super_particle.emitting = current_step == SnowStep.Super
	pass
