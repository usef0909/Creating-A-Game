class_name EnemyProjectile
extends CharacterBody2D

@export var speed: float = 700.0
@export var turn_rate: float = 8.0
@export var max_lifetime: float = 3.0

var target: ChasingEnemy
var direction: Vector2 = Vector2.RIGHT
var damage: float = 15.0
var burn_damage_per_tick: float = 0.0
var burn_tick_interval: float = 0.5
var burn_duration: float = 0.0
var burn_spread_radius: float = 0.0
var burn_spread_interval: float = 0.75
var _lifetime: float = 0.0


func _physics_process(delta: float) -> void:
	_lifetime += delta
	if _lifetime >= max_lifetime or not is_instance_valid(target) or target.health <= 0.0:
		queue_free()
		return

	var target_direction := global_position.direction_to(target.global_position)
	direction = direction.slerp(target_direction, clampf(turn_rate * delta, 0.0, 1.0)).normalized()
	rotation = direction.angle()
	var collision := move_and_collide(direction * speed * delta)
	if collision == null:
		return

	var collider := collision.get_collider()
	if collider == target and collider is ChasingEnemy:
		var enemy := collider as ChasingEnemy
		enemy.take_damage(damage)
		if burn_duration > 0.0 and burn_damage_per_tick > 0.0:
			enemy.apply_burn(
				burn_duration,
				burn_damage_per_tick,
				burn_tick_interval,
				burn_spread_radius,
				burn_spread_interval
			)
	queue_free()
