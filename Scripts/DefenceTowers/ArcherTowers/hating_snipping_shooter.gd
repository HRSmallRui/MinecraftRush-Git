extends Shooter

@onready var shoot_audio: AudioStreamPlayer = $ShootAudio
@onready var reloading_audio: AudioStreamPlayer = $ReloadingAudio
@onready var power_gun_aduio: AudioStreamPlayer = $PowerGunAduio
@onready var power_shoot_audio: AudioStreamPlayer = $PowerShootAudio
@onready var smoke_particle: GPUParticles2D = $SmokeParticle
@onready var fire_particle: GPUParticles2D = $FireParticle


func anim_offset():
	match animation:
		"shoot_back","shoot_front","idle_front":
			offset = Vector2(-15,0) if flip_h else Vector2.ZERO
		"skill1_shoot":
			offset = Vector2(-15,-10) if flip_h else Vector2(-2,-10)
	pass


func shoot_audio_play():
	shoot_audio.play()
	pass


func frame_condition():
	super()
	if animation == "shoot_back" or animation == "shoot_front":
		if frame == 39:
			reloading_audio.play()
		if frame == summon_frame+1:
			var summon_pos: Vector2 = front_flip.global_position if flip_h else front_no_flip.global_position
			EffectManager.instance.play_explosion_effect(summon_pos,Vector2.ONE*0.2,Color.WHITE,1)
			smoke_process(summon_pos)
			fire_process(summon_pos)
	if animation == "skill1_shoot" and frame == 42:
		power_shoot_audio.play()
	pass


func smoke_process(summon_pos: Vector2):
	smoke_particle.global_position = summon_pos
	smoke_particle.emitting = true
	await get_tree().create_timer(1,false).timeout
	smoke_particle.emitting = false
	pass


func fire_process(summon_pos: Vector2, amount: int = 50):
	fire_particle.global_position = summon_pos
	fire_particle.amount = amount
	fire_particle.emitting = true
	pass
