class_name PlayerController
extends CharacterBody2D

signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal token_count_changed(current: int)

@onready var push_area: Area2D = $PushArea
@onready var player_sprite: AnimatedSprite2D = $Sprite2D
@onready var knight_sprite: Sprite2D = $KnightSprite

@export var player_data: PlayerData
@export var weapon_scene: PackedScene

var health: float = 0.0
var stamina: float = 0.0
var tokens: int = 0
var is_dead: bool = false
var is_knight: bool = false
var _is_sprinting: bool = false
var _sprint_locked_until_half: bool = false
var _regen_delay_remaining: float = 0.0
var _weapon_slots: Array[Node2D] = []
var _armor_slots: Array[ArmorData] = []
var _facing_animation: StringName = &"walk_down"


func _ready() -> void:
	is_knight = RunConfig.selected_character_id == RunConfig.CHARACTER_KNIGHT
	knight_sprite.visible = is_knight
	player_sprite.visible = not is_knight
	for slot_index in 4:
		_armor_slots.append(null)
	_apply_selected_starting_weapon()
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


func _apply_selected_starting_weapon() -> void:
	var current_weapon := get_node_or_null("Weapon") as AutoTargetWeapon
	if current_weapon == null or RunConfig.starting_weapon_data == null:
		return
	current_weapon.configure_weapon(RunConfig.starting_weapon_data)


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_walk_animation(Vector2.ZERO, false)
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
	_update_walk_animation(direction, get_real_velocity().length_squared() > 1.0)


func _update_walk_animation(direction: Vector2, is_moving: bool) -> void:
	if is_knight:
		return
	if not direction.is_zero_approx():
		_facing_animation = _animation_for_direction(direction)
	if not is_moving:
		if player_sprite.animation != _facing_animation:
			player_sprite.animation = _facing_animation
		player_sprite.stop()
		player_sprite.frame = 0
		return
	if player_sprite.animation != _facing_animation:
		player_sprite.play(_facing_animation)
	elif not player_sprite.is_playing():
		player_sprite.play()
	player_sprite.speed_scale = 1.35 if _is_sprinting else 1.0


func _animation_for_direction(direction: Vector2) -> StringName:
	if absf(direction.x) > absf(direction.y):
		return &"walk_right" if direction.x > 0.0 else &"walk_left"
	return &"walk_down" if direction.y > 0.0 else &"walk_up"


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


func take_damage(amount: float, attack_strength: int = 0) -> void:
	if is_dead or amount <= 0.0:
		return
	if is_knight:
		amount = _calculate_armored_damage(amount, attack_strength)
		if amount <= 0.0:
			return

	health = maxf(0.0, health - amount)
	health_changed.emit(health, player_data.max_health)
	if health <= 0.0:
		is_dead = true
		_is_sprinting = false
		velocity = Vector2.ZERO


func equip_armor(armor_data: ArmorData) -> bool:
	if not is_knight or armor_data == null:
		return false
	var slot_index := int(armor_data.armor_slot)
	if slot_index < 0 or slot_index >= _armor_slots.size():
		return false
	_armor_slots[slot_index] = armor_data
	return true


func get_armor_slots() -> Array[ArmorData]:
	return _armor_slots.duplicate()


func get_armor_for_slot(slot_index: int) -> ArmorData:
	if slot_index < 0 or slot_index >= _armor_slots.size():
		return null
	return _armor_slots[slot_index]


func _calculate_armored_damage(damage_dealt: float, attack_strength: int) -> float:
	var armor_pieces: Array[Dictionary] = []
	for armor in _armor_slots:
		if is_instance_valid(armor):
			armor_pieces.append({"resistance": armor.resistance})
		else:
			armor_pieces.append({"resistance": 0})
	armor_pieces.sort_custom(func(left: Dictionary, right: Dictionary) -> bool:
		return int(left["resistance"]) > int(right["resistance"])
	)

	var strength_remaining := maxi(0, attack_strength)
	var broken_pieces := 0
	var effective_resistance := 0
	for armor_piece in armor_pieces:
		var resistance := int(armor_piece["resistance"])
		if resistance > 0 and strength_remaining > 0:
			var strength_applied := mini(resistance, strength_remaining)
			resistance -= strength_applied
			strength_remaining -= strength_applied
			if resistance == 0:
				broken_pieces += 1
		effective_resistance += resistance

	if damage_dealt <= float(effective_resistance):
		return 0.0
	var divisor := maxf(1.0, float(effective_resistance) / 4.0 - float(broken_pieces))
	return minf(damage_dealt, (damage_dealt - float(effective_resistance)) / divisor)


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


func equip_weapon(weapon_data: WeaponData) -> bool:
	if not can_equip_weapon() or weapon_data == null:
		return false

	if weapon_scene == null:
		return false
	var weapon := weapon_scene.instantiate() as AutoTargetWeapon
	if weapon == null:
		return false
	weapon.weapon_data = weapon_data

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
