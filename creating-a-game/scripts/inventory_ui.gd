extends CanvasLayer

signal reorder_requested(from_index: int, to_index: int)
signal close_requested

const SLOT_SCRIPT: Script = preload("res://scripts/inventory_slot.gd")

var _weapon_slots: Array[Node2D] = []
var _armor_slots: Array[ArmorData] = []
var _is_knight: bool = false
var _slots_grid: GridContainer
var _armor_grid: GridContainer
var _title: Label
var _armor_tooltip: PanelContainer
var _armor_tooltip_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	visible = false


func open_inventory(weapon_slots: Array[Node2D], is_knight: bool = false, armor_slots: Array[ArmorData] = []) -> void:
	_weapon_slots = weapon_slots.duplicate()
	_is_knight = is_knight
	_armor_slots = armor_slots.duplicate()
	_refresh_slots()
	visible = true


func refresh_inventory(weapon_slots: Array[Node2D], is_knight: bool = false, armor_slots: Array[ArmorData] = []) -> void:
	_weapon_slots = weapon_slots.duplicate()
	_is_knight = is_knight
	_armor_slots = armor_slots.duplicate()
	_refresh_slots()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_E or key_event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_requested.emit()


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
	panel.offset_left = -440.0
	panel.offset_top = -235.0
	panel.offset_right = 440.0
	panel.offset_bottom = 235.0
	panel.add_theme_stylebox_override("panel", _make_panel_style())
	screen.add_child(panel)
	_armor_tooltip = PanelContainer.new()
	_armor_tooltip.visible = false
	_armor_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_armor_tooltip.z_index = 10
	_armor_tooltip.custom_minimum_size = Vector2(240.0, 0.0)
	_armor_tooltip.add_theme_stylebox_override("panel", _make_panel_style())
	screen.add_child(_armor_tooltip)
	_armor_tooltip_label = Label.new()
	_armor_tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_armor_tooltip_label.add_theme_font_size_override("font_size", 14)
	_armor_tooltip.add_child(_armor_tooltip_label)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	_title = Label.new()
	_title.text = "WEAPON INVENTORY"
	_title.add_theme_font_size_override("font_size", 26)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	var close_hint := Label.new()
	close_hint.text = "E / ESC TO CLOSE"
	close_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(close_hint)

	var instructions := Label.new()
	instructions.text = "DRAG WEAPONS BETWEEN NUMBERED SLOTS TO REARRANGE"
	layout.add_child(instructions)

	var content_row := HBoxContainer.new()
	content_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_row.add_theme_constant_override("separation", 16)
	layout.add_child(content_row)
	_slots_grid = GridContainer.new()
	_slots_grid.columns = 3
	_slots_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slots_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_slots_grid.add_theme_constant_override("h_separation", 12)
	_slots_grid.add_theme_constant_override("v_separation", 10)
	content_row.add_child(_slots_grid)
	var armor_column := VBoxContainer.new()
	armor_column.custom_minimum_size.x = 240
	armor_column.add_theme_constant_override("separation", 8)
	content_row.add_child(armor_column)
	var armor_title := Label.new()
	armor_title.text = "ARMOR"
	armor_title.add_theme_font_size_override("font_size", 20)
	armor_column.add_child(armor_title)
	_armor_grid = GridContainer.new()
	_armor_grid.columns = 2
	_armor_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_armor_grid.add_theme_constant_override("h_separation", 8)
	_armor_grid.add_theme_constant_override("v_separation", 8)
	armor_column.add_child(_armor_grid)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	layout.add_child(footer)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(140.0, 40.0)
	close_button.pressed.connect(func() -> void: close_requested.emit())
	footer.add_child(close_button)

	for slot_index in 6:
		var slot := PanelContainer.new()
		slot.set_script(SLOT_SCRIPT)
		slot.call("configure", slot_index, null)
		_slots_grid.add_child(slot)
		slot.connect("reorder_requested", _on_slot_reorder_requested)
	for armor_index in 4:
		var armor_slot := _create_armor_slot(armor_index)
		_armor_grid.add_child(armor_slot)
	_armor_grid.get_parent().visible = false


func _refresh_slots() -> void:
	if not is_instance_valid(_slots_grid):
		return
	var slot_controls := _slots_grid.get_children()
	for slot_index in 6:
		var weapon: Node2D = _weapon_slots[slot_index] if slot_index < _weapon_slots.size() else null
		slot_controls[slot_index].custom_minimum_size.x = 162.0 if _is_knight else 205.0
		slot_controls[slot_index].call("configure", slot_index, weapon)
	_armor_grid.get_parent().visible = _is_knight
	_title.text = "KNIGHT INVENTORY" if _is_knight else "WEAPON INVENTORY"
	for slot_index in 4:
		var armor: ArmorData = _armor_slots[slot_index] if slot_index < _armor_slots.size() else null
		_configure_armor_slot(_armor_grid.get_child(slot_index) as PanelContainer, slot_index, armor)


func _create_armor_slot(slot_index: int) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(112.0, 145.0)
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 4)
	slot.add_child(stack)
	var name_label := Label.new()
	name_label.name = "SlotName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(name_label)
	var icon := TextureRect.new()
	icon.name = "ArmorIcon"
	icon.custom_minimum_size = Vector2(76, 62)
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(icon)
	var item_label := Label.new()
	item_label.name = "ArmorName"
	item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item_label.add_theme_font_size_override("font_size", 11)
	item_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(item_label)
	slot.set_meta("armor_slot_index", slot_index)
	slot.set_meta("name_label", name_label)
	slot.set_meta("icon", icon)
	slot.set_meta("item_label", item_label)
	slot.mouse_entered.connect(func() -> void: _show_armor_stats(slot_index, slot))
	slot.mouse_exited.connect(_hide_armor_stats)
	return slot


func _configure_armor_slot(slot: PanelContainer, slot_index: int, armor: ArmorData) -> void:
	var slot_names := ["HELMET", "CHEST", "LEGGINGS", "BOOTS"]
	slot.get_meta("name_label").text = slot_names[slot_index]
	if armor == null:
		slot.get_meta("icon").texture = null
		slot.get_meta("item_label").text = "EMPTY"
		slot.tooltip_text = ""
	else:
		slot.get_meta("icon").texture = armor.icon_texture
		slot.get_meta("item_label").text = armor.display_name
		slot.tooltip_text = ""


func _show_armor_stats(slot_index: int, slot: Control) -> void:
	if not _is_knight or slot_index >= _armor_slots.size() or _armor_slots[slot_index] == null:
		return
	var armor: ArmorData = _armor_slots[slot_index]
	_armor_tooltip_label.text = "%s\nSlot: %s\nResistance: %d" % [armor.display_name, armor.get_slot_name(), armor.resistance]
	var view_size := get_viewport().get_visible_rect().size
	var slot_rect := slot.get_global_rect()
	var tooltip_size := Vector2(240.0, 88.0)
	var tooltip_position := slot_rect.position + Vector2(slot_rect.size.x + 8.0, 0.0)
	if tooltip_position.x + tooltip_size.x > view_size.x - 8.0:
		tooltip_position.x = slot_rect.position.x - tooltip_size.x - 8.0
	tooltip_position.x = clampf(tooltip_position.x, 8.0, view_size.x - tooltip_size.x - 8.0)
	tooltip_position.y = clampf(slot_rect.position.y, 8.0, view_size.y - tooltip_size.y - 8.0)
	_armor_tooltip.position = tooltip_position
	_armor_tooltip.visible = true


func _hide_armor_stats() -> void:
	_armor_tooltip.visible = false


func _on_slot_reorder_requested(from_index: int, to_index: int) -> void:
	reorder_requested.emit(from_index, to_index)


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.09, 0.11, 1.0)
	style.border_color = Color(0.36, 0.42, 0.44, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	return style
