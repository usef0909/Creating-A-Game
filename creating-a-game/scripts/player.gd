class_name PlayerController
extends CharacterBody2D

signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal token_count_changed(current: int)

@onready var push_area: Area2D = $PushArea

@export var player_data: PlayerData

var health: float = 0.0
var stamina: float = 0.0
var tokens: int = 0
var is_dead: bool = false
var _is_sprinting: bool = false
var _sprint_locked_until_half: bool = false
var _regen_delay_remaining: float = 0.0
var _weapon_slots: Array[Node2D] = []


func _ready() -> void:
	for child in get_children():
		if child.is_in_group("equipped_weapons") and child is Node2D:
			_weapon_slots.append(child as Node2D)
	while _weapon_slots.size() < 6:
		_weapon_slots.append(null)
	_refresh_weapon_positions()
	health = player_data.max_health
	stamina = player_data.max_stamina
	health_changed.emit(health, player_data.max_health)
	stamina_changed.emit(stamina, player_data.max_stamina)


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var sprint_requested := Input.is_action_pressed("sprint") and not direction.is_zero_approx()
	if _sprint_locked_until_half and stamina >= player_data.max_stamina * 0.5:
		_sprint_locked_until_half = false

	_is_sprinting = sprint_requested and stamina > 0.0 and not _sprint_locked_until_half
	if _is_sprinting:
		stamina = maxf(0.0, stamina - player_data.stamina_drain_per_second * delta)
		_regen_delay_remaining = player_data.stamina_regen_delay
		if stamina <= 0.0:
			_sprint_locked_until_half = true
		stamina_changed.emit(stamina, player_data.max_stamina)
	else:
		if _regen_delay_remaining > 0.0:
			_regen_delay_remaining = maxf(0.0, _regen_delay_remaining - delta)
		elif stamina < player_data.max_stamina:
			stamina = minf(player_data.max_stamina, stamina + player_data.stamina_regen_per_second * delta)
			stamina_changed.emit(stamina, player_data.max_stamina)
			if _sprint_locked_until_half and stamina >= player_data.max_stamina * 0.5:
				_sprint_locked_until_half = false

	var current_speed := player_data.walk_speed * player_data.sprint_multiplier if _is_sprinting else player_data.walk_speed
	velocity = direction * current_speed
	_push_collided_enemies(direction, current_speed)
	move_and_slide()


func _push_collided_enemies(direction: Vector2, push_speed: float) -> void:
	if direction.is_zero_approx():
		return

	for collider in push_area.get_overlapping_bodies():
		if not collider.is_in_group("pushable"):
			continue
		var direction_to_enemy := global_position.direction_to(collider.global_position)
		if direction.dot(direction_to_enemy) < 0.25:
			continue
		collider.call("apply_push", direction, push_speed)


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return

	health = maxf(0.0, health - amount)
	health_changed.emit(health, player_data.max_health)
	if health <= 0.0:
		is_dead = true
		_is_sprinting = false
		velocity = Vector2.ZERO


func collect_tokens(amount: int) -> void:
	if amount <= 0:
		return

	tokens += amount
	token_count_changed.emit(tokens)


func spend_tokens(amount: int) -> bool:
	if amount <= 0 or tokens < amount:
		return false

	tokens -= amount
	token_count_changed.emit(tokens)
	return true


func get_weapon_count() -> int:
	var weapon_count := 0
	for weapon in _weapon_slots:
		if is_instance_valid(weapon):
			weapon_count += 1
	return weapon_count


func can_equip_weapon() -> bool:
	return get_weapon_count() < 6


func equip_weapon(weapon_scene: PackedScene) -> bool:
	if not can_equip_weapon() or weapon_scene == null:
		return false

	var weapon := weapon_scene.instantiate() as Node2D
	if weapon == null:
		return false

	var weapon_index := _weapon_slots.find(null)
	if weapon_index < 0:
		return false
	add_child(weapon)
	weapon.add_to_group("equipped_weapons")
	_weapon_slots[weapon_index] = weapon
	_refresh_weapon_positions()
	return true


func get_weapon_slots() -> Array[Node2D]:
	return _weapon_slots.duplicate()


func reorder_weapon_slots(from_index: int, to_index: int) -> bool:
	if from_index < 0 or from_index >= _weapon_slots.size():
		return false
	if to_index < 0 or to_index >= _weapon_slots.size() or from_index == to_index:
		return false
	if not is_instance_valid(_weapon_slots[from_index]):
		return false

	var dragged_weapon := _weapon_slots[from_index]
	_weapon_slots[from_index] = _weapon_slots[to_index]
	_weapon_slots[to_index] = dragged_weapon
	_refresh_weapon_positions()
	return true


func _refresh_weapon_positions() -> void:
	for slot_index in _weapon_slots.size():
		var weapon := _weapon_slots[slot_index]
		if is_instance_valid(weapon):
			weapon.position = Vector2(30.0, 0.0).rotated(TAU * float(slot_index) / 6.0)
