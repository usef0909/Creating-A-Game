class_name ArmorData
extends Resource

enum Slot { HELMET, CHEST_PLATE, LEGGINGS, BOOTS }

@export var display_name: String = "Armor"
@export var armor_slot: Slot = Slot.HELMET
@export_range(1, 5, 1) var min_resistance: int = 1
@export_range(1, 5, 1) var max_resistance: int = 5
@export_range(1, 100, 1) var price: int = 10
@export var icon_texture: Texture2D

var resistance: int = 1


func get_slot_name() -> String:
	match armor_slot:
		Slot.HELMET:
			return "Helmet"
		Slot.CHEST_PLATE:
			return "Chest Plate"
		Slot.LEGGINGS:
			return "Leggings"
		Slot.BOOTS:
			return "Boots"
	return "Armor"
