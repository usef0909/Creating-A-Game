extends Node2D

const TRAVELER_SCENE: PackedScene = preload("res://scenes/traveler.tscn")
const EMBER_WEAPON_DATA: WeaponData = preload("res://resources/weapon_ember.tres")
const BLASTER_WEAPON_DATA: WeaponData = preload("res://resources/weapon_default.tres")
const ARMOR_OFFERS: Array[ArmorData] = [
	preload("res://resources/armor_palisade_helm.tres"),
	preload("res://resources/armor_cairn_chest.tres"),
	preload("res://resources/armor_ridge_leggings.tres"),
	preload("res://resources/armor_stoneward_boots.tres")
]

@onready var player: PlayerController = $Player
@onready var health_label: Label = $HUD/Panel/Stats/HealthLabel
@onready var health_bar: ProgressBar = $HUD/Panel/Stats/HealthBar
@onready var stamina_label: Label = $HUD/Panel/Stats/StaminaLabel
@onready var stamina_bar: ProgressBar = $HUD/Panel/Stats/StaminaBar
@onready var token_label: Label = $HUD/Panel/Stats/TokenLabel
@onready var traveler_prompt: Label = $HUD/TravelerPrompt
@onready var minimap: Control = $HUD/Minimap
@onready var shop_ui: CanvasLayer = $ShopUI
@onready var inventory_ui: CanvasLayer = $InventoryUI

var _rng := RandomNumberGenerator.new()
var _traveler: Node2D
var _weapon_data: WeaponData
var _shop_stock: Array[Dictionary] = []
var _shop_is_open: bool = false
var _inventory_is_open: bool = false
var _traveler_level: int = 1
var _traveler_progress: int = 0
var _traveler_level_cost: int = 20


func _ready() -> void:
	_rng.randomize()
	_weapon_data = BLASTER_WEAPON_DATA
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.token_count_changed.connect(_on_token_count_changed)
	shop_ui.connect("purchase_requested", _on_purchase_requested)
	shop_ui.connect("leave_requested", _on_leave_requested)
	shop_ui.connect("relocate_requested", _on_relocate_requested)
	inventory_ui.connect("reorder_requested", _on_inventory_reorder_requested)
	inventory_ui.connect("close_requested", _on_inventory_close_requested)
	_on_health_changed(player.health, player.player_data.max_health)
	_on_stamina_changed(player.stamina, player.player_data.max_stamina)
	_on_token_count_changed(player.tokens)
	_spawn_traveler()


func _process(_delta: float) -> void:
	if _shop_is_open or _inventory_is_open or not is_instance_valid(_traveler):
		traveler_prompt.hide()
		return

	var close_enough := player.global_position.distance_to(_traveler.global_position) <= 76.0
	traveler_prompt.visible = close_enough


func _unhandled_input(event: InputEvent) -> void:
	if _shop_is_open or _inventory_is_open or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.keycode != KEY_E:
		return
	if is_instance_valid(_traveler) and player.global_position.distance_to(_traveler.global_position) <= 76.0:
		_open_shop()
	else:
		_open_inventory()
	get_viewport().set_input_as_handled()


func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_label.text = "HP  %d / %d" % [roundi(current), roundi(maximum)]


func _on_stamina_changed(current: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
	stamina_label.text = "SPRINT  %d / %d" % [roundi(current), roundi(maximum)]


func _on_token_count_changed(current: int) -> void:
	token_label.text = "TOKENS  %d" % current


func _spawn_traveler(previous_position: Variant = null) -> void:
	_traveler = TRAVELER_SCENE.instantiate() as Node2D
	add_child(_traveler)
	var spawn_position := player.global_position
	for attempt in 12:
		var angle := _rng.randf_range(0.0, TAU)
		var distance := _rng.randf_range(1800.0, 2800.0)
		spawn_position = player.global_position + Vector2.RIGHT.rotated(angle) * distance
		if not previous_position is Vector2 or spawn_position.distance_to(previous_position) >= 300.0:
			break
	_traveler.global_position = spawn_position
	_refresh_traveler_stock()
	minimap.call("set_targets", player, _traveler)


func _refresh_traveler_stock() -> void:
	_shop_stock.clear()
	var offer_pool: Array[Dictionary] = []
	for blaster_copy in 2:
		offer_pool.append({
			"available": true,
			"price": _rng.randi_range(10, 20),
			"weapon_data": _weapon_data
		})
	offer_pool.append({
		"available": true,
		"price": _rng.randi_range(20, 30),
		"weapon_data": EMBER_WEAPON_DATA
	})
	if player.is_knight:
		for armor_data in ARMOR_OFFERS:
			var rolled_armor := armor_data.duplicate() as ArmorData
			rolled_armor.resistance = _rng.randi_range(armor_data.min_resistance, armor_data.max_resistance)
			offer_pool.append({
				"available": true,
				"offer_type": "armor",
				"price": rolled_armor.price,
				"armor_data": rolled_armor
			})
	offer_pool.shuffle()
	for offer_index in mini(3, offer_pool.size()):
		_shop_stock.append(offer_pool[offer_index])


func _open_shop() -> void:
	if _shop_is_open or not is_instance_valid(_traveler):
		return

	_shop_is_open = true
	traveler_prompt.hide()
	shop_ui.call(
		"open_shop",
		_shop_stock,
		_weapon_data,
		_traveler_level,
		_traveler_progress,
		_traveler_level_cost,
		player.tokens,
		player.get_weapon_count()
	)
	get_tree().paused = true


func _open_inventory() -> void:
	_inventory_is_open = true
	inventory_ui.call("open_inventory", player.get_weapon_slots(), player.is_knight, player.get_armor_slots())
	get_tree().paused = true


func _on_inventory_reorder_requested(from_index: int, to_index: int) -> void:
	if not _inventory_is_open:
		return
	if player.reorder_weapon_slots(from_index, to_index):
		inventory_ui.call("refresh_inventory", player.get_weapon_slots(), player.is_knight, player.get_armor_slots())


func _on_inventory_close_requested() -> void:
	if not _inventory_is_open:
		return
	inventory_ui.visible = false
	_inventory_is_open = false
	get_tree().paused = false


func _on_purchase_requested(slot_index: int) -> void:
	if not _shop_is_open or slot_index < 0 or slot_index >= _shop_stock.size():
		return
	var offer: Dictionary = _shop_stock[slot_index]
	if not bool(offer.get("available", false)):
		return
	var price := int(offer.get("price", 0))
	var is_armor: bool = offer.get("offer_type", "weapon") == "armor"
	if player.tokens < price or (is_armor and not player.is_knight) or (not is_armor and not player.can_equip_weapon()):
		_refresh_shop_ui()
		return
	if is_armor:
		if not player.equip_armor(offer.get("armor_data") as ArmorData):
			return
	else:
		if not player.equip_weapon(offer.get("weapon_data") as WeaponData):
			return
	if not player.spend_tokens(price):
		return

	offer["available"] = false
	_shop_stock[slot_index] = offer
	_traveler_progress += price
	while _traveler_progress >= _traveler_level_cost:
		_traveler_progress -= _traveler_level_cost
		_traveler_level += 1
		_traveler_level_cost = 20 + (_traveler_level - 1) * 10
	_refresh_shop_ui()


func _refresh_shop_ui() -> void:
	shop_ui.call(
		"refresh_shop",
		_shop_stock,
		_traveler_level,
		_traveler_progress,
		_traveler_level_cost,
		player.tokens,
		player.get_weapon_count()
	)


func _on_leave_requested() -> void:
	if not _shop_is_open:
		return
	shop_ui.visible = false
	get_tree().paused = false
	_shop_is_open = false


func _on_relocate_requested() -> void:
	if not _shop_is_open:
		return
	var previous_position: Variant = _traveler.global_position if is_instance_valid(_traveler) else null
	shop_ui.visible = false
	get_tree().paused = false
	_shop_is_open = false
	if is_instance_valid(_traveler):
		_traveler.queue_free()
	_traveler = null
	_spawn_traveler(previous_position)
