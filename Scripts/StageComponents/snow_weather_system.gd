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
#@export var gradient_offset_list: Array[float]
@export var view_scale_list: Array[float]
@export var dark_energy_list: Array[float]
@export var snow_step_name_list: Array[String]
@export var snow_step_list: Array[SnowStep]

@onready var small_particle: GPUParticles2D = $CanvasLayer/ParticleGroup/SmallParticle
@onready var medium_particle: GPUParticles2D = $CanvasLayer/ParticleGroup/MediumParticle
@onready var big_particle: GPUParticles2D = $CanvasLayer/ParticleGroup/BigParticle
@onready var super_particle: GPUParticles2D = $CanvasLayer/ParticleGroup/SuperParticle
@onready var dark_light: PointLight2D = $DarkLight
@onready var view: Sprite2D = $CanvasLayer/View
@onready var weather_label: Label = $CanvasLayer/WeatherLabel

var current_step: SnowStep
#var linked_gradient: Gradient
var gradient_target_value: float = 0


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
	#linked_gradient = gradient_texture.gradient
	weather_label.modulate.a = 0
	weather_initialize()
	Stage.instance.wave_summon.connect(on_new_wave_comming)
	pass


func weather_initialize():
	update_particle_emitting()
	#linked_gradient.offsets[0] = gradient_offset_list[current_step]
	view.scale = Vector2.ONE * view_scale_list[current_step]
	dark_light.energy = dark_energy_list[current_step]
	Stage.instance.is_dark_time = current_step > SnowStep.None
	if current_step > SnowStep.None:
		show_weather_tip()
	pass


func update_particle_emitting():
	small_particle.emitting = current_step == SnowStep.Small
	medium_particle.emitting = current_step == SnowStep.Medium
	big_particle.emitting = current_step == SnowStep.Big
	super_particle.emitting = current_step == SnowStep.Super
	pass


func show_weather_tip():
	weather_label.text = snow_step_name_list[current_step]
	create_tween().tween_property(weather_label,"modulate:a",1,0.5)
	await get_tree().create_timer(3,false).timeout
	create_tween().tween_property(weather_label,"modulate:a",0,0.5)
	pass


func on_new_wave_comming(wave_count: int):
	var new_step: SnowStep = snow_step_list[wave_count-1]
	create_tween().tween_property(view,"scale",Vector2.ONE * view_scale_list[new_step],2)
	create_tween().tween_property(dark_light,"energy",dark_energy_list[new_step],0.6)
	Stage.instance.is_dark_time = new_step > SnowStep.None
	if current_step != new_step:
		current_step = new_step

		show_weather_tip()
	current_step = new_step
	update_particle_emitting()
	pass
