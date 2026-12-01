extends Control

const GAME_SCENE_PATH := "res://scenes/main.tscn"
const PLAYER_ICON: Texture2D = preload("res://icon.svg")
const KNIGHT_ICON: Texture2D = preload("res://assets/knight_icon.svg")
const PLAYER_DATA: PlayerData = preload("res://resources/player_default.tres")
const BLASTER_DATA: WeaponData = preload("res://resources/weapon_default.tres")
const EMBER_DATA: WeaponData = preload("res://resources/weapon_ember.tres")

enum Page { MAIN, CHARACTER_BROWSE, WEAPON_BROWSE, CHARACTER_SELECT, WEAPON_SELECT }

const COLOR_BACKGROUND := Color("#181c22")
const COLOR_PANEL := Color("#272d35")
const COLOR_CARD := Color("#f2eddf")
const COLOR_CARD_ALT := Color("#e8e1d0")
const COLOR_TEXT := Color("#242a31")
const COLOR_MUTED := Color("#66717a")
const COLOR_ACCENT := Color("#e36d37")
const COLOR_ACCENT_DARK := Color("#a94727")

var _page: Page = Page.MAIN
var _selected_character: int = -1
var _selected_weapon: int = -1
var _content_root: Control


func _ready() -> void:
	var background := ColorRect.new()
	background.color = COLOR_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_show_page(Page.MAIN)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.keycode != KEY_ESCAPE:
		return
	match _page:
		Page.CHARACTER_BROWSE, Page.WEAPON_BROWSE, Page.CHARACTER_SELECT:
			_show_page(Page.MAIN)
		Page.WEAPON_SELECT:
			_show_page(Page.CHARACTER_SELECT)
		Page.MAIN:
			return
	get_viewport().set_input_as_handled()


func _show_page(page: Page) -> void:
	_page = page
	if is_instance_valid(_content_root):
		_content_root.queue_free()
	_content_root = Control.new()
	_content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_content_root)

	if page == Page.MAIN:
		_build_main_menu()
	else:
		_build_selection_page()


func _build_main_menu() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content_root.add_child(center)

	var menu := VBoxContainer.new()
	menu.custom_minimum_size = Vector2(340, 0)
	menu.add_theme_constant_override("separation", 12)
	center.add_child(menu)
	menu.add_child(_label("MAIN MENU", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	menu.add_child(_menu_button("PLAY", func() -> void:
		_selected_character = -1
		_show_page(Page.CHARACTER_SELECT)
	))
	menu.add_child(_menu_button("CHARACTERS", func() -> void:
		_selected_character = 0
		_show_page(Page.CHARACTER_BROWSE)
	))
	menu.add_child(_menu_button("WEAPONS", func() -> void:
		_selected_weapon = 0
		_show_page(Page.WEAPON_BROWSE)
	))


func _build_selection_page() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_bottom", 24)
	_content_root.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var is_character_page := _page == Page.CHARACTER_BROWSE or _page == Page.CHARACTER_SELECT
	var selection_page := _page == Page.CHARACTER_SELECT or _page == Page.WEAPON_SELECT
	var title := "CHARACTERS" if is_character_page else "WEAPONS"
	layout.add_child(_label(title, 24, Color.WHITE))

	if is_character_page:
		if _selected_character >= 0:
			layout.add_child(_character_details())
		else:
			layout.add_child(_empty_details("Select the character below."))
	else:
		if _selected_weapon >= 0:
			layout.add_child(_weapon_details(_selected_weapon))
		else:
			layout.add_child(_empty_details("Select a weapon below."))

	if selection_page:
		var play_row := CenterContainer.new()
		play_row.custom_minimum_size = Vector2(0, 48)
		layout.add_child(play_row)
		var play_button := _menu_button("PLAY", _continue_from_selection)
		play_button.custom_minimum_size = Vector2(240, 46)
		play_button.disabled = _selected_character < 0 if is_character_page else _selected_weapon < 0
		play_row.add_child(play_button)

	var roster_center := CenterContainer.new()
	roster_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(roster_center)
	var roster := HBoxContainer.new()
	roster.alignment = BoxContainer.ALIGNMENT_CENTER
	roster.add_theme_constant_override("separation", 16)
	roster_center.add_child(roster)
	if is_character_page:
		roster.add_child(_roster_card("Default Player", PLAYER_ICON, 0, true))
		roster.add_child(_roster_card("Knight", KNIGHT_ICON, 1, true))
	else:
		roster.add_child(_roster_card(BLASTER_DATA.display_name, BLASTER_DATA.icon_texture, 0, false))
		roster.add_child(_roster_card(EMBER_DATA.display_name, EMBER_DATA.icon_texture, 1, false))


func _character_details() -> Control:
	var is_knight := _selected_character == 1
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 24)
	var portrait := TextureRect.new()
	portrait.texture = KNIGHT_ICON if is_knight else PLAYER_ICON
	portrait.custom_minimum_size = Vector2(190, 190)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(portrait)
	var stats := VBoxContainer.new()
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 5)
	content.add_child(stats)
	stats.add_child(_label("KNIGHT" if is_knight else "DEFAULT PLAYER", 24, COLOR_TEXT))
	stats.add_child(_label("HEALTH  %d     STAMINA  %d" % [roundi(PLAYER_DATA.max_health), roundi(PLAYER_DATA.max_stamina)], 15, COLOR_TEXT))
	stats.add_child(_label("WALK SPEED  %d px/s     SPRINT SPEED  %d px/s" % [roundi(PLAYER_DATA.walk_speed), roundi(PLAYER_DATA.walk_speed * PLAYER_DATA.sprint_multiplier)], 15, COLOR_TEXT))
	if is_knight:
		stats.add_child(_label("ABILITY  ·  ARMOR", 15, COLOR_ACCENT_DARK))
		stats.add_child(_label("Equip Helmet, Chest Plate, Leggings and Boots. Armor reduces incoming damage.", 14, COLOR_TEXT))
	else:
		stats.add_child(_label("ABILITY  ·  SPRINT", 15, COLOR_ACCENT_DARK))
		stats.add_child(_label("Left Shift: move 1.5× faster. Uses 30 stamina/s; regeneration starts after a 1-second cooldown.", 14, COLOR_TEXT))
	return _details_panel(content)


func _weapon_details(index: int) -> Control:
	var data := _weapon_data(index)
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 24)
	var icon := TextureRect.new()
	icon.texture = data.icon_texture
	icon.custom_minimum_size = Vector2(190, 150)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(icon)
	var stats := VBoxContainer.new()
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 7)
	content.add_child(stats)
	stats.add_child(_label(data.display_name.to_upper(), 24, COLOR_TEXT))
	stats.add_child(_label("DAMAGE  %d     FIRE RATE  %.1f/s     RANGE  %d px" % [roundi(data.projectile_damage), 1.0 / data.fire_interval, roundi(data.target_range)], 15, COLOR_TEXT))
	stats.add_child(_label("ABILITY  ·  AUTO-TARGET", 15, COLOR_ACCENT_DARK))
	var ability := "Automatically targets and fires at the closest enemy in range."
	if data.burn_duration > 0.0:
		ability += "\nBurn: %d damage every %.1f seconds for %.0f seconds; spreads within %d px." % [roundi(data.burn_damage_per_tick), data.burn_tick_interval, data.burn_duration, roundi(data.burn_spread_radius)]
	stats.add_child(_label(ability, 14, COLOR_TEXT))
	return _details_panel(content)


func _details_panel(content: Control) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 215)
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_CARD, COLOR_ACCENT_DARK, 2))
	panel.add_child(content)
	return panel


func _empty_details(prompt: String) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 215)
	panel.add_theme_stylebox_override("panel", _panel_style(COLOR_PANEL, COLOR_ACCENT_DARK, 2))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var prompt_label := _label(prompt, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	prompt_label.custom_minimum_size.x = 400.0
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	center.add_child(prompt_label)
	panel.add_child(center)
	return panel


func _roster_card(title: String, texture: Texture2D, index: int, is_character: bool) -> Button:
	var selected_index := _selected_character if is_character else _selected_weapon
	var card := Button.new()
	card.custom_minimum_size = Vector2(180, 160)
	var border := COLOR_ACCENT if selected_index == index else COLOR_CARD_ALT
	card.add_theme_stylebox_override("normal", _panel_style(COLOR_CARD, border, 3))
	card.add_theme_stylebox_override("hover", _panel_style(COLOR_CARD_ALT, COLOR_ACCENT, 3))
	card.add_theme_stylebox_override("pressed", _panel_style(COLOR_CARD_ALT, COLOR_ACCENT_DARK, 3))
	var inner_margin := MarginContainer.new()
	inner_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner_margin.add_theme_constant_override("margin_left", 8)
	inner_margin.add_theme_constant_override("margin_top", 8)
	inner_margin.add_theme_constant_override("margin_right", 8)
	inner_margin.add_theme_constant_override("margin_bottom", 8)
	inner_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(inner_margin)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 7)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_margin.add_child(content)
	var image := TextureRect.new()
	image.texture = texture
	image.custom_minimum_size = Vector2(90, 90)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(image)
	var name_label := _label(title, 15, COLOR_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(name_label)
	card.pressed.connect(func() -> void:
		if is_character:
			_selected_character = index
		else:
			_selected_weapon = index
		_show_page(_page)
	)
	return card


func _continue_from_selection() -> void:
	if _page == Page.CHARACTER_SELECT and _selected_character >= 0:
		RunConfig.selected_character_id = RunConfig.CHARACTER_KNIGHT if _selected_character == 1 else RunConfig.CHARACTER_DEFAULT
		_selected_weapon = -1
		_show_page(Page.WEAPON_SELECT)
	elif _page == Page.WEAPON_SELECT and _selected_weapon >= 0:
		RunConfig.starting_weapon_data = _weapon_data(_selected_weapon)
		get_tree().change_scene_to_file(GAME_SCENE_PATH)


func _weapon_data(index: int) -> WeaponData:
	return BLASTER_DATA if index == 0 else EMBER_DATA


func _menu_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(270, 48)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(COLOR_ACCENT, COLOR_ACCENT_DARK, 2))
	button.add_theme_stylebox_override("hover", _panel_style(COLOR_ACCENT_DARK, COLOR_ACCENT_DARK, 2))
	button.add_theme_stylebox_override("pressed", _panel_style(COLOR_ACCENT_DARK, COLOR_TEXT, 2))
	button.pressed.connect(action)
	return button


func _label(text: String, size: int, color: Color, alignment: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = alignment
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _panel_style(background: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	return style
