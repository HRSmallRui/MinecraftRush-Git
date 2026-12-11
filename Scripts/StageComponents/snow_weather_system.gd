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

@onready var small_particle: GPUParticles2D = $CanvasLayer/SmallParticle
@onready var medium_particle: GPUParticles2D = $CanvasLayer/MediumParticle
@onready var big_particle: GPUParticles2D = $CanvasLayer/BigParticle
@onready var super_particle: GPUParticles2D = $CanvasLayer/SuperParticle
@onready var dark_light: PointLight2D = $DarkLight


func _init() -> void:
	instance = self
	pass


func _ready() -> void:
	small_particle.emitting = false
	medium_particle.emitting = false
	big_particle.emitting = false
	super_particle.emitting = false
	weather_initialize()
	pass


func weather_initialize():
	
	pass
