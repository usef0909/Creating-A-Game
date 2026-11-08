class_name EnemySpawner
extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_interval: float = 2.0
@export var minimum_spawn_distance: float = 280.0
@export var maximum_spawn_distance: float = 460.0
@export var maximum_active_enemies: int = 30
@export_range(0.0, 1.0) var group_spawn_chance: float = 0.15
@export var minimum_group_size: int = 5
@export var maximum_group_size: int = 7
@export_range(1, 128) var spawn_attempts: int = 64

@onready var spawn_timer: Timer = $SpawnTimer

var _random := RandomNumberGenerator.new()
var _spawn_clearance_shape := CircleShape2D.new()


func _ready() -> void:
	_random.randomize()
	_spawn_clearance_shape.radius = 20.0
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_try_spawn_wave)
	var navigation_map := get_world_2d().navigation_map
	while NavigationServer2D.map_get_iteration_id(navigation_map) == 0:
		await get_tree().physics_frame
	spawn_timer.start()
	_try_spawn_wave()


func _try_spawn_wave() -> void:
	if enemy_scene == null:
		return
	var available_slots := maximum_active_enemies - get_tree().get_nodes_in_group("enemies").size()
	if available_slots <= 0:
		return

	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if not is_instance_valid(player) or player.is_dead:
		return

	var pack_size := 1
	if _random.randf() < group_spawn_chance:
		pack_size = _random.randi_range(minimum_group_size, maximum_group_size)
	if pack_size > available_slots:
		return

	var pack_spread := minf(96.0, maxf(0.0, (maximum_spawn_distance - minimum_spawn_distance) * 0.49))
	var pack_distance := _random.randf_range(
		minimum_spawn_distance + pack_spread,
		maximum_spawn_distance - pack_spread
	)
	var pack_center := (
		player.global_position
		+ Vector2.RIGHT.rotated(_random.randf_range(0.0, TAU)) * pack_distance
	)
	var spawned_enemies: Array[ChasingEnemy] = []
	var reserved_positions: Array[Vector2] = []
	for _index in pack_size:
		var enemy := _spawn_one_enemy(player, reserved_positions, pack_center, pack_spread)
		if enemy == null:
			for spawned_enemy in spawned_enemies:
				spawned_enemy.queue_free()
			return
		spawned_enemies.append(enemy)


func _spawn_one_enemy(
	player: PlayerController, reserved_positions: Array[Vector2], pack_center: Vector2, pack_spread: float
) -> ChasingEnemy:
	var space_state := get_world_2d().direct_space_state
	for _attempt in spawn_attempts:
		var candidate: Vector2
		if pack_spread > 0.0 and pack_center != Vector2.ZERO:
			candidate = (
				pack_center
				+ Vector2.RIGHT.rotated(_random.randf_range(0.0, TAU)) * _random.randf_range(0.0, pack_spread)
			)
		else:
			var angle := _random.randf_range(0.0, TAU)
			var distance := _random.randf_range(minimum_spawn_distance, maximum_spawn_distance)
			candidate = player.global_position + Vector2.RIGHT.rotated(angle) * distance
		if candidate.distance_to(player.global_position) < minimum_spawn_distance:
			continue
		if candidate.distance_to(player.global_position) > maximum_spawn_distance:
			continue
		var overlaps_pack_member := false
		for reserved_position in reserved_positions:
			if candidate.distance_to(reserved_position) < 40.0:
				overlaps_pack_member = true
				break
		if overlaps_pack_member:
			continue
		if not _is_spawn_clear(space_state, candidate):
			continue

		var enemy := enemy_scene.instantiate() as ChasingEnemy
		get_tree().current_scene.add_child(enemy)
		enemy.global_position = candidate
		reserved_positions.append(candidate)
		return enemy
	return null


func _is_spawn_clear(space_state: PhysicsDirectSpaceState2D, position: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _spawn_clearance_shape
	query.transform = Transform2D(0.0, position)
	query.collision_mask = 3
	query.collide_with_bodies = true
	return space_state.intersect_shape(query, 1).is_empty()
