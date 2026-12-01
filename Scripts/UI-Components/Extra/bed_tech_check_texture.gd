extends TextureRect

@export var tech_type: int
@export var tech_level: int = 1


func _ready() -> void:
	mouse_entered.connect(on_mouse_entered)
	mouse_exited.connect(on_mouse_exited)
	pass


func on_mouse_entered():
	BedUI.instance.on_tech_intro_show(tech_type,tech_level)
	pass


func on_mouse_exited():
	BedUI.instance.on_tech_intro_hide()
	pass
