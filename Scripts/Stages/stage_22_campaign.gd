extends Stage

@export var stage_image_step2: Texture2D
@export var stage_image_step3: Texture2D
@export var slash_shader_material: ShaderMaterial
@export var slash_texture: Texture2D
@export_group("LeftHidingGroup","left_")
@export var left_tree_mask_group: Array[Sprite2D]
@export var left_path_mask: Sprite2D
@export var left_linked_enemy_path_group: Array[EnemyPath]
@export var left_path_collision_shape: CollisionPolygon2D
@export var left_linked_firerain_random_region: NavigationRegion2D
@export var left_slash_marker_group: Node2D
@export var left_hide_tower_group: Array[DefenceTower]
@export_group("RightHidingGroup","right_")
@export var right_tree_mask_group: Array[Sprite2D]
@export var right_path_mask: Sprite2D
@export var right_linked_enemy_path_group: Array[EnemyPath]
@export var right_path_collision_shape: CollisionPolygon2D
@export var right_linked_firerain_random_region: NavigationRegion2D
@export var right_slash_marker_group: Node2D
@export var right_hide_tower_group: Array[DefenceTower]

@onready var slash_audio: AudioStreamPlayer = $AudioManager/SlashAudio


func wave_tip(wave_count: int):
	match wave_count:
		7:
			await get_tree().create_timer(10,false).timeout
			open_left_path()
		12:
			await get_tree().create_timer(5,false).timeout
			open_right_path()
	pass


func open_left_path():
	tree_group_disappear(left_tree_mask_group,0.2)
	slash_group_spawn(left_slash_marker_group)
	create_tween().tween_property(left_path_mask,"modulate:a",0,0.5)
	await get_tree().create_timer(0.5,false).timeout
	for enemy_path in left_linked_enemy_path_group:
		enemy_path.enabled = true
	left_path_collision_shape.disabled = false
	left_linked_firerain_random_region.enabled = true
	for tower in left_hide_tower_group:
		tower.show()
	pass


func open_right_path():
	tree_group_disappear(right_tree_mask_group,0.3)
	slash_group_spawn(right_slash_marker_group)
	create_tween().tween_property(right_path_mask,"modulate:a",0,0.5)
	await get_tree().create_timer(0.6,false).timeout
	for enemy_path in right_linked_enemy_path_group:
		enemy_path.enabled = true
	right_path_collision_shape.disabled = false
	right_linked_firerain_random_region.enabled = true
	for tower in right_hide_tower_group:
		tower.show()
	pass


func summon_slash_sprite(spawn_pos: Vector2):
	slash_audio.play()
	var slash_sprite: Sprite2D = Sprite2D.new()
	slash_sprite.texture = slash_texture
	slash_sprite.material = slash_shader_material
	slash_sprite.rotation_degrees = randf_range(0,360)
	slash_sprite.position = spawn_pos
	Stage.instance.bullets.add_child(slash_sprite)
	await get_tree().create_timer(0.2,false).timeout
	slash_sprite.queue_free()
	pass


func tree_disappear(tree_sprite: Sprite2D):
	var tree_disappear_tween: Tween = create_tween()
	tree_disappear_tween.tween_property(tree_sprite,"modulate:a",0,0.3)
	EffectManager.instance.play_explosion_effect(tree_sprite.global_position)
	await tree_disappear_tween.finished
	tree_sprite.hide()
	pass


func tree_group_disappear(tree_group: Array[Sprite2D], interval_time: float):
	for tree_sprite in tree_group:
		tree_disappear(tree_sprite)
		await get_tree().create_timer(interval_time,false).timeout
	pass


func slash_group_spawn(marker_group: Node2D, interval_time: float = 0.15):
	for marker: Marker2D in marker_group.get_children():
		if marker == null: continue
		summon_slash_sprite(marker.global_position)
		await get_tree().create_timer(interval_time,false).timeout
	pass
