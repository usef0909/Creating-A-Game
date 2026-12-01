extends CanvasLayer

signal purchase_requested(slot_index: int)
signal leave_requested
signal relocate_requested

var _stock: Array[Dictionary] = []
var _weapon_data: WeaponData
var _shop_level: int = 1
var _progress: float = 0.0
var _progress_required: float = 20.0
var _token_count: int = 0
var _weapon_count: int = 1
var _cards_row: HBoxContainer
var _level_label: Label
var _token_label: Label
var _progress_bar: ProgressBar
var _progress_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	visible = false


func open_shop(
	stock: Array[Dictionary],
	weapon_data: WeaponData,
	shop_level: int,
	progress: float,
	progress_required: float,
	token_count: int,
	weapon_count: int
) -> void:
	_stock = stock.duplicate(true)
	_weapon_data = weapon_data
	_shop_level = shop_level
	_progress = progress
	_progress_required = progress_required
	_token_count = token_count
	_weapon_count = weapon_count
	_update_interface()
	visible = true


func refresh_shop(
	stock: Array[Dictionary],
	shop_level: int,
	progress: float,
	progress_required: float,
	token_count: int,
	weapon_count: int
) -> void:
	_stock = stock.duplicate(true)
	_shop_level = shop_level
	_progress = progress
	_progress_required = progress_required
	_token_count = token_count
	_weapon_count = weapon_count
	_update_interface()


func _build_interface() -> void:
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.015, 0.02, 0.03, 0.78)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	screen.add_child(dimmer)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -465.0
	panel.offset_top = -258.0
	panel.offset_right = 465.0
	panel.offset_bottom = 258.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.075, 0.09, 0.11, 1.0), Color(0.36, 0.42, 0.44, 1.0), 2))
	screen.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.text = "TRAVELER'S SHOP"
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_token_label = Label.new()
	_token_label.add_theme_font_size_override("font_size", 20)
	header.add_child(_token_label)

	_level_label = Label.new()
	_level_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(_level_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 18)
	_progress_bar.show_percentage = false
	layout.add_child(_progress_bar)
	_progress_label = Label.new()
	layout.add_child(_progress_label)

	_cards_row = HBoxContainer.new()
	_cards_row.custom_minimum_size.y = 270
	_cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_row.add_theme_constant_override("separation", 12)
	layout.add_child(_cards_row)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	layout.add_child(footer)
	var relocate_button := Button.new()
	relocate_button.text = "RELOCATE"
	relocate_button.custom_minimum_size = Vector2(150, 42)
	relocate_button.pressed.connect(func() -> void: relocate_requested.emit())
	footer.add_child(relocate_button)
	var leave_button := Button.new()
	leave_button.text = "LEAVE"
	leave_button.custom_minimum_size = Vector2(150, 42)
	leave_button.pressed.connect(func() -> void: leave_requested.emit())
	footer.add_child(leave_button)


func _update_interface() -> void:
	_level_label.text = "TRAVELER LEVEL %d  ·  WEAPONS %d / 6" % [_shop_level, _weapon_count]
	_progress_bar.max_value = _progress_required
	_progress_bar.value = _progress
	_progress_label.text = "%d / %d TOKENS SPENT TOWARD LEVEL %d" % [roundi(_progress), roundi(_progress_required), _shop_level + 1]
	_token_label.text = "TOKENS  %d" % _token_count

	for child in _cards_row.get_children():
		child.queue_free()
	for index in _stock.size():
		_cards_row.add_child(_create_offer_card(index))


func _create_offer_card(index: int) -> Control:
	var offer: Dictionary = _stock[index]
	if offer.get("offer_type", "weapon") == "armor":
		return _create_armor_offer_card(index, offer)
	var offer_data := offer.get("weapon_data", _weapon_data) as WeaponData
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(205, 274)
	card.add_theme_stylebox_override("panel", _panel_style(Color(0.12, 0.14, 0.16, 1.0), Color(0.42, 0.46, 0.47, 1.0), 1))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	card.add_child(content)

	var icon_holder := CenterContainer.new()
	icon_holder.custom_minimum_size = Vector2(0, 90)
	content.add_child(icon_holder)
	if offer_data != null and offer_data.icon_texture != null:
		var icon := TextureRect.new()
		icon.texture = offer_data.icon_texture
		icon.custom_minimum_size = Vector2(90, 70)
		icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_holder.add_child(icon)

	var name_label := Label.new()
	name_label.text = offer_data.display_name if offer_data != null else "Weapon"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	content.add_child(name_label)

	var damage_label := Label.new()
	damage_label.text = "DAMAGE: %d" % roundi(offer_data.projectile_damage) if offer_data != null else "DAMAGE: —"
	damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(damage_label)

	var fire_rate := 1.0 / offer_data.fire_interval if offer_data != null and offer_data.fire_interval > 0.0 else 0.0
	var fire_rate_label := Label.new()
	fire_rate_label.text = "FIRE RATE: %.1f / sec" % fire_rate
	fire_rate_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(fire_rate_label)
	if offer_data != null and offer_data.burn_duration > 0.0:
		var effect_label := Label.new()
		effect_label.text = "BURN: %d / %.1fs · SPREAD %dpx" % [roundi(offer_data.burn_damage_per_tick), offer_data.burn_duration, roundi(offer_data.burn_spread_radius)]
		effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		effect_label.add_theme_color_override("font_color", Color(1.0, 0.58, 0.25))
		effect_label.add_theme_font_size_override("font_size", 12)
		content.add_child(effect_label)

	var buy_button := Button.new()
	buy_button.custom_minimum_size = Vector2(0, 42)
	buy_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not bool(offer.get("available", false)):
		buy_button.text = "SOLD OUT"
		buy_button.disabled = true
	else:
		var price: int = int(offer.get("price", 0))
		buy_button.text = "BUY  ·  %d TOKENS" % price
		buy_button.disabled = _token_count < price or _weapon_count >= 6
		if _weapon_count >= 6:
			buy_button.text = "WEAPON LIMIT"
		var slot_index := index
		buy_button.pressed.connect(func() -> void: purchase_requested.emit(slot_index))
	content.add_child(buy_button)
	return card


func _create_armor_offer_card(index: int, offer: Dictionary) -> Control:
	var armor_data := offer.get("armor_data") as ArmorData
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(205, 274)
	card.add_theme_stylebox_override("panel", _panel_style(Color(0.12, 0.14, 0.16, 1.0), Color(0.42, 0.46, 0.47, 1.0), 1))
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	card.add_child(content)
	var icon_holder := CenterContainer.new()
	icon_holder.custom_minimum_size = Vector2(0, 90)
	content.add_child(icon_holder)
	if armor_data != null and armor_data.icon_texture != null:
		var icon := TextureRect.new()
		icon.texture = armor_data.icon_texture
		icon.custom_minimum_size = Vector2(82, 72)
		icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_holder.add_child(icon)
	var title := Label.new()
	title.text = armor_data.display_name if armor_data != null else "Armor"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 16)
	content.add_child(title)
	var stats := Label.new()
	stats.text = "%s\nRESISTANCE: %d" % [armor_data.get_slot_name(), armor_data.resistance] if armor_data != null else "Armor"
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(stats)
	var buy_button := Button.new()
	buy_button.custom_minimum_size = Vector2(0, 42)
	buy_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not bool(offer.get("available", false)):
		buy_button.text = "SOLD OUT"
		buy_button.disabled = true
	else:
		var price := int(offer.get("price", 0))
		buy_button.text = "BUY  ·  %d TOKENS" % price
		buy_button.disabled = _token_count < price
		var slot_index := index
		buy_button.pressed.connect(func() -> void: purchase_requested.emit(slot_index))
	content.add_child(buy_button)
	return card


func _panel_style(background: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(5)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	return style
