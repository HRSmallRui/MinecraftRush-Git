extends ShooterBullet

@export var bullet_damage: DamageBlock

@onready var fire_sprite: Sprite2D = $BulletSprite/FireSprite
@onready var smoke_particle: GPUParticles2D = $BulletSprite/SmokeParticle
@onready var move_particle: GPUParticles2D = $BulletSprite/MoveParticle
@onready var damaged_area: Area2D = $DamagedArea


func _ready() -> void:
	super()
	damaged_area.global_position = target_position
	pass


func _process(delta: float) -> void:
	fire_sprite.scale.y = randf_range(0.1,1)
	pass


func _on_move_finshed() -> void:
	bullet_sprite.self_modulate.a = 0
	fire_sprite.hide()
	smoke_particle.emitting = false
	move_particle.emitting = false
	AudioManager.instance.play_explosion_audio()
	EffectManager.instance.play_explosion_effect(target_position)
	EffectManager.instance.play_smoke_effect(target_position)
	var enemy_list: Array[Enemy]
	for body in damaged_area.get_overlapping_bodies():
		var enemy: Enemy = body.owner
		enemy_list.append(enemy)
	var damage_rate: float = HeroBlockerPassiveDamageRateGetter.instance.get_damage_rate(enemy_list.size())
	for enemy in enemy_list:
		var current_damage: int = bullet_damage.get_damage() * damage_rate
		enemy.take_damage(current_damage,DataProcess.DamageType.ExplodeDamage,0,false,null,true,true)
	
	var show_text: String
	match randi_range(0,1):
		0: show_text = "轰！"
		1: show_text = "砰！"
	TextEffect.text_effect_show(show_text,TextEffect.TextEffectType.Bombard,position + Vector2(0,-40))
	pass # Replace with function body.
