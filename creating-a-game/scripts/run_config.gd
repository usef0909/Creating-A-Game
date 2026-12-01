extends Node

const CHARACTER_DEFAULT := "default"
const CHARACTER_KNIGHT := "knight"

var selected_character_id: String = CHARACTER_DEFAULT
var starting_weapon_data: WeaponData


func _ready() -> void:
	starting_weapon_data = load("res://resources/weapon_ember.tres") as WeaponData
