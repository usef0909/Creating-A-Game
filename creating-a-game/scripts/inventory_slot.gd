extends PanelContainer

signal reorder_requested(from_index: int, to_index: int)

var slot_index: int = -1
var weapon: Node2D
var _weapon_data: WeaponData
var _slot_label: Label
var _icon: TextureRect
var _name_label: Label


func configure(index: int, equipped_weapon: Node2D) -> void:
	slot_index = index
	weapon = equipped_weapon
	_weapon_data = weapon.get("weapon_data") as WeaponData if is_instance_valid(weapon) else null
	if is_node_ready():
		_update_contents()


func _ready() -> void:
	custom_minimum_size = Vector2(205.0, 142.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", _make_style())
	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 4)
	add_child(layout)

	_slot_label = Label.new()
	_slot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_slot_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(_slot_label)

	var icon_holder := CenterContainer.new()
	icon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_holder.custom_minimum_size = Vector2(0.0, 62.0)
	layout.add_child(icon_holder)
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.custom_minimum_size = Vector2(82.0, 55.0)
	_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_holder.add_child(_icon)

	_name_label = Label.new()
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(_name_label)
	_update_contents()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not is_instance_valid(weapon):
		return null

	var preview := TextureRect.new()
	preview.texture = _weapon_data.icon_texture if _weapon_data != null else null
	preview.custom_minimum_size = Vector2(82.0, 55.0)
	preview.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)
	return {"from_index": slot_index}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("from_index") and int(data["from_index"]) != slot_index


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	reorder_requested.emit(int(data["from_index"]), slot_index)


func _update_contents() -> void:
	if not is_instance_valid(_slot_label):
		return
	_slot_label.text = "SLOT %d" % (slot_index + 1)
	if is_instance_valid(weapon) and _weapon_data != null:
		_icon.texture = _weapon_data.icon_texture
		_name_label.text = _weapon_data.display_name
	else:
		_icon.texture = null
		_name_label.text = "EMPTY"


func _make_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.14, 0.16, 1.0)
	style.border_color = Color(0.42, 0.46, 0.47, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 10.0
	style.content_margin_top = 8.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 8.0
	return style
