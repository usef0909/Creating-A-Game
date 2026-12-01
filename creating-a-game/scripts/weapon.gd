class_name AutoTargetWeapon
extends Node2D

const FIRE_BREATH_ANIMATION: StringName = &"Fire Breath"

@export var weapon_data: WeaponData

@onready var muzzle: Marker2D = $Muzzle
@onready var weapon_visual: Sprite2D = $WeaponVisual
@onready var damage_ray: ShapeCast2D = $DamageRay
@onready var firing_effect: AnimatedSprite2D = $FiringEffect

var current_target: ChasingEnemy
var _fire_cooldown: float = 0.0
var _player: PlayerController


func _ready() -> void:
	_player = get_parent() as PlayerController
	_apply_weapon_data()


func configure_weapon(data: WeaponData) -> void:
	weapon_data = data
	if is_node_ready():
		_apply_weapon_data()


func _apply_weapon_data() -> void:
	if weapon_data == null:
		return
	weapon_visual.texture = weapon_data.weapon_texture
	weapon_visual.scale = Vector2.ONE * weapon_data.weapon_scale
	weapon_visual.rotation = deg_to_rad(weapon_data.weapon_rotation_degrees)
	weapon_visual.position = weapon_data.weapon_offset
	muzzle.position = weapon_data.muzzle_offset
	damage_ray.position = weapon_data.muzzle_offset
	damage_ray.target_position = Vector2(weapon_data.raycast_length, 0.0)
	var ray_shape := damage_ray.shape as RectangleShape2D
	if ray_shape != null:
		ray_shape.size = Vector2(2.0, weapon_data.raycast_width)
	firing_effect.sprite_frames = weapon_data.firing_animation
	if weapon_data.firing_animation != null and weapon_data.firing_animation.has_animation(FIRE_BREATH_ANIMATION):
		firing_effect.animation = FIRE_BREATH_ANIMATION
	firing_effect.scale = Vector2.ONE * weapon_data.firing_animation_scale
	firing_effect.position = weapon_data.muzzle_offset + weapon_data.firing_effect_offset
	firing_effect.visible = false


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
	if not is_instance_valid(current_target):
		return
	if weapon_data.attack_mode == WeaponData.AttackMode.RAYCAST:
		_fire_ray()
		_play_firing_animation()
		return
	if weapon_data.projectile_scene == null:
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
	_play_firing_animation()


func _play_firing_animation() -> void:
	if weapon_data.firing_animation == null or not weapon_data.firing_animation.has_animation(FIRE_BREATH_ANIMATION):
		return
	firing_effect.visible = true
	firing_effect.frame = 0
	firing_effect.play(FIRE_BREATH_ANIMATION)


func _on_firing_effect_animation_finished() -> void:
	firing_effect.stop()
	firing_effect.visible = false


func _fire_ray() -> void:
	damage_ray.force_shapecast_update()
	var hit_enemies: Dictionary = {}
	for hit_index in range(damage_ray.get_collision_count()):
		var collider := damage_ray.get_collider(hit_index)
		if not collider is ChasingEnemy:
			continue
		var enemy := collider as ChasingEnemy
		var enemy_id := enemy.get_instance_id()
		if hit_enemies.has(enemy_id) or enemy.health <= 0.0:
			continue
		hit_enemies[enemy_id] = true
		_apply_hit_to_enemy(enemy)


func _apply_hit_to_enemy(enemy: ChasingEnemy) -> void:
	enemy.take_damage(weapon_data.projectile_damage)
	if enemy.health > 0.0 and weapon_data.burn_duration > 0.0 and weapon_data.burn_damage_per_tick > 0.0:
		enemy.apply_burn(
			weapon_data.burn_duration,
			weapon_data.burn_damage_per_tick,
			weapon_data.burn_tick_interval,
			weapon_data.burn_spread_radius,
			weapon_data.burn_spread_interval
		)
