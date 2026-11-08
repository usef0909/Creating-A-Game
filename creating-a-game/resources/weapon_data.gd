class_name WeaponData
extends Resource

@export var display_name: String = "Auto Blaster"
@export var icon_texture: Texture2D
@export var target_range: float = 400.0
@export var fire_interval: float = 0.25
@export var projectile_damage: float = 15.0
@export var projectile_scene: PackedScene
@export var burn_damage_per_tick: float = 0.0
@export var burn_tick_interval: float = 0.5
@export var burn_duration: float = 0.0
@export var burn_spread_radius: float = 0.0
@export var burn_spread_interval: float = 0.75
