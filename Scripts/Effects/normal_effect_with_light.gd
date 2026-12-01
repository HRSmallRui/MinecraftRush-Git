extends AnimatedSprite2D

@export var light_disappearing_time: float = 0.5


func _ready() -> void:
	await animation_finished
	queue_free()
	pass
