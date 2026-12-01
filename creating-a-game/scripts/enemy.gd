class_name ChasingEnemy
extends CharacterBody2D

signal died(enemy: ChasingEnemy)

@export var enemy_data: EnemyData

@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var burn_visual: Node2D = $BurnVisual

var health: float = 40.0
var player: PlayerController
var _attack_cooldown: float = 0.0
var _push_direction: Vector2 = Vector2.ZERO
var _push_velocity: Vector2 = Vector2.ZERO
var _navigation_goal_locked: bool = false
var _burn_remaining: float = 0.0
var _burn_tick_remaining: float = 0.0
var _burn_spread_remaining: float = 0.0
var _burn_damage_per_tick: float = 0.0
var _burn_tick_interval: float = 0.5
var _burn_spread_radius: float = 0.0
var _burn_spread_interval: float = 0.75
var _burn_visual_time: float = 0.0
var _base_sprite_modulate: Color


func _ready() -> void:
	_base_sprite_modulate = sprite.modulate
	burn_visual.hide()
	health = enemy_data.max_health
	player = get_tree().get_first_node_in_group("player") as PlayerController
	navigation_agent.path_desired_distance = enemy_data.path_desired_distance
	navigation_agent.target_desired_distance = enemy_data.target_desired_distance
	navigation_agent.path_max_distance = enemy_data.path_max_distance
	navigation_agent.avoidance_enabled = enemy_data.navigation_avoidance_enabled
	navigation_agent.max_speed = enemy_data.chase_speed
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	await get_tree().physics_frame
	if is_instance_valid(player):
		navigation_agent.target_position = player.global_position


func _physics_process(delta: float) -> void:
	_update_burning(delta)
	if health <= 0.0:
		return
	if not is_instance_valid(player) or player.is_dead:
		navigation_agent.velocity = Vector2.ZERO
		return

	var line_of_sight_clear := _has_line_of_sight_to_player()
	var direction: Vector2
	if line_of_sight_clear:
		_navigation_goal_locked = false
		if navigation_agent.target_position.distance_to(player.global_position) > 8.0:
			navigation_agent.target_position = player.global_position
		direction = global_position.direction_to(player.global_position)
	else:
		if not _navigation_goal_locked:
			navigation_agent.target_position = player.global_position
			_navigation_goal_locked = true
		var next_path_position := navigation_agent.get_next_path_position()
		direction = global_position.direction_to(next_path_position)
		if navigation_agent.is_navigation_finished():
			direction = Vector2.ZERO

	var desired_velocity := direction * enemy_data.chase_speed
	if not _push_direction.is_zero_approx():
		desired_velocity = _push_direction * _push_velocity.length()
		navigation_agent.max_speed = maxf(enemy_data.chase_speed, _push_velocity.length())
	else:
		navigation_agent.max_speed = enemy_data.chase_speed
	_push_direction = Vector2.ZERO
	_push_velocity = Vector2.ZERO
	navigation_agent.velocity = desired_velocity

	if global_position.distance_to(player.global_position) <= enemy_data.attack_range:
		_attack_cooldown -= delta
		if _attack_cooldown <= 0.0:
			player.take_damage(enemy_data.attack_damage, enemy_data.attack_strength)
			_attack_cooldown = enemy_data.attack_interval
	else:
		_attack_cooldown = 0.0


func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()


func apply_push(direction: Vector2, speed: float) -> void:
	if direction.is_zero_approx():
		return

	_push_direction = direction.normalized()
	_push_velocity = _push_direction * speed


func take_damage(amount: float) -> void:
	if health <= 0.0 or amount <= 0.0:
		return

	health = maxf(0.0, health - amount)
	if health <= 0.0:
		died.emit(self)
		_drop_tokens()
		queue_free()


func is_burning() -> bool:
	return _burn_remaining > 0.0


func apply_burn(
	duration: float,
	damage_per_tick: float,
	tick_interval: float,
	spread_radius: float,
	spread_interval: float
) -> void:
	if health <= 0.0 or duration <= 0.0 or damage_per_tick <= 0.0:
		return
	_burn_remaining = maxf(_burn_remaining, duration)
	_burn_damage_per_tick = maxf(_burn_damage_per_tick, damage_per_tick)
	_burn_tick_interval = maxf(0.05, tick_interval)
	_burn_spread_radius = maxf(_burn_spread_radius, spread_radius)
	_burn_spread_interval = maxf(0.1, spread_interval)
	_burn_tick_remaining = minf(_burn_tick_remaining, _burn_tick_interval) if _burn_tick_remaining > 0.0 else _burn_tick_interval
	_burn_spread_remaining = minf(_burn_spread_remaining, _burn_spread_interval) if _burn_spread_remaining > 0.0 else _burn_spread_interval
	burn_visual.show()


func _update_burning(delta: float) -> void:
	if _burn_remaining <= 0.0:
		if burn_visual.visible:
			burn_visual.hide()
			sprite.modulate = _base_sprite_modulate
		return
	_burn_remaining = maxf(0.0, _burn_remaining - delta)
	_burn_visual_time += delta
	sprite.modulate = Color(1.0, 0.48 + 0.12 * sin(_burn_visual_time * 18.0), 0.18, 1.0)
	burn_visual.rotation = _burn_visual_time * 2.5
	burn_visual.scale = Vector2.ONE * (1.0 + 0.08 * sin(_burn_visual_time * 16.0))
	_burn_tick_remaining -= delta
	if _burn_tick_remaining <= 0.0:
		_burn_tick_remaining += _burn_tick_interval
		take_damage(_burn_damage_per_tick)
		if health <= 0.0:
			return
	_burn_spread_remaining -= delta
	if _burn_spread_remaining <= 0.0:
		_burn_spread_remaining += _burn_spread_interval
		if _burn_spread_radius > 0.0:
			for candidate in get_tree().get_nodes_in_group("enemies"):
				if candidate == self or not candidate is ChasingEnemy:
					continue
				var other := candidate as ChasingEnemy
				if other.health > 0.0 and not other.is_burning() and global_position.distance_to(other.global_position) <= _burn_spread_radius:
					other.apply_burn(_burn_remaining, _burn_damage_per_tick, _burn_tick_interval, _burn_spread_radius, _burn_spread_interval)


func _drop_tokens() -> void:
	if enemy_data.token_pickup_scene == null:
		return

	var drop_count := randi_range(3, 5) if randf() < enemy_data.bonus_token_drop_chance else randi_range(1, 2)
	var drop_parent := get_tree().current_scene
	if drop_parent == null:
		drop_parent = get_parent()

	for index in drop_count:
		var token := enemy_data.token_pickup_scene.instantiate() as Area2D
		drop_parent.add_child(token)
		var angle := TAU * float(index) / float(drop_count) + randf_range(-0.2, 0.2)
		var offset := Vector2.RIGHT.rotated(angle) * randf_range(12.0, 24.0)
		token.global_position = global_position + offset


func _has_line_of_sight_to_player() -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position)
	query.collision_mask = 1
	query.exclude = [get_rid(), player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()
