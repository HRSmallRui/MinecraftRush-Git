extends Node2D

@onready var lightning_sprite: AnimatedSprite2D = $LightningSprite
@onready var lightning_audio: AudioStreamPlayer = $LightningAudio


func _ready() -> void:
	await get_tree().create_timer(2,false).timeout
	queue_free()
	pass
