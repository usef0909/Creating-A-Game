extends CanvasLayer

signal reorder_requested(from_index: int, to_index: int)
signal close_requested

const SLOT_SCRIPT: Script = preload("res://scripts/inventory_slot.gd")

var _weapon_slots: Array[Node2D] = []
var _slots_grid: GridContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_interface()
	visible = false


func open_inventory(weapon_slots: Array[Node2D]) -> void:
	_weapon_slots = weapon_slots.duplicate()
	_refresh_slots()
	visible = true


func refresh_inventory(weapon_slots: Array[Node2D]) -> void:
	_weapon_slots = weapon_slots.duplicate()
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
	panel.offset_left = -370.0
	panel.offset_top = -235.0
	panel.offset_right = 370.0
	panel.offset_bottom = 235.0
	panel.add_theme_stylebox_override("panel", _make_panel_style())
	screen.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.text = "WEAPON INVENTORY"
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_hint := Label.new()
	close_hint.text = "E / ESC TO CLOSE"
	close_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(close_hint)

	var instructions := Label.new()
	instructions.text = "DRAG WEAPONS BETWEEN NUMBERED SLOTS TO REARRANGE"
	layout.add_child(instructions)

	_slots_grid = GridContainer.new()
	_slots_grid.columns = 3
	_slots_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_slots_grid.add_theme_constant_override("h_separation", 12)
	_slots_grid.add_theme_constant_override("v_separation", 10)
	layout.add_child(_slots_grid)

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


func _refresh_slots() -> void:
	if not is_instance_valid(_slots_grid):
		return
	var slot_controls := _slots_grid.get_children()
	for slot_index in 6:
		var weapon: Node2D = _weapon_slots[slot_index] if slot_index < _weapon_slots.size() else null
		slot_controls[slot_index].call("configure", slot_index, weapon)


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
