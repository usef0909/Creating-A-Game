class_name AutoTargetWeapon
extends Node2D

@export var weapon_data: WeaponData

@onready var muzzle: Marker2D = $Muzzle

var current_target: ChasingEnemy
var _fire_cooldown: float = 0.0
var _player: PlayerController


func _ready() -> void:
	_player = get_parent() as PlayerController


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player) or _player.is_dead:
		current_target = null
		return

	if not _is_target_valid(current_target):
		current_target = _find_closest_target()

	if not is_instance_valid(current_target):
		return

	var aim_direction := global_position.direction_to(current_target.global_position)
	global_rotation = aim_direction.angle()
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	if _fire_cooldown <= 0.0:
		_fire_at_target(aim_direction)
		_fire_cooldown = weapon_data.fire_interval


func _is_target_valid(target: Variant) -> bool:
	if not is_instance_valid(target) or not target is ChasingEnemy:
		return false
	var enemy := target as ChasingEnemy
	return (
		not enemy.is_queued_for_deletion()
		and enemy.health > 0.0
		and global_position.distance_to(enemy.global_position) <= weapon_data.target_range
	)


func _find_closest_target() -> ChasingEnemy:
	var closest: ChasingEnemy
	var closest_distance := weapon_data.target_range
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is ChasingEnemy or not _is_target_valid(candidate):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < closest_distance:
			closest = candidate
			closest_distance = distance
	return closest


func _fire_at_target(aim_direction: Vector2) -> void:
	if weapon_data.projectile_scene == null or not is_instance_valid(current_target):
		return

	var projectile := weapon_data.projectile_scene.instantiate() as EnemyProjectile
	projectile.target = current_target
	projectile.direction = aim_direction
	projectile.damage = weapon_data.projectile_damage
	projectile.burn_damage_per_tick = weapon_data.burn_damage_per_tick
	projectile.burn_tick_interval = weapon_data.burn_tick_interval
	projectile.burn_duration = weapon_data.burn_duration
	projectile.burn_spread_radius = weapon_data.burn_spread_radius
	projectile.burn_spread_interval = weapon_data.burn_spread_interval
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = muzzle.global_position
