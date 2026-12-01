class_name WeaponData
extends Resource

enum AttackMode { PROJECTILE, RAYCAST }

@export var display_name: String = "Auto Blaster"
@export var icon_texture: Texture2D
@export var weapon_texture: Texture2D
@export_range(0.01, 1.0, 0.01) var weapon_scale: float = 0.3
@export_range(-180.0, 180.0, 0.1) var weapon_rotation_degrees: float = 0.0
@export var weapon_offset: Vector2 = Vector2.ZERO
@export var muzzle_offset: Vector2 = Vector2(18.0, 0.0)
@export var target_range: float = 400.0
@export var fire_interval: float = 0.25
@export var projectile_damage: float = 15.0
@export var attack_mode: AttackMode = AttackMode.PROJECTILE
@export_range(1.0, 128.0, 1.0) var raycast_width: float = 24.0
@export_range(1.0, 1200.0, 1.0) var raycast_length: float = 400.0
@export var firing_animation: SpriteFrames
@export_range(0.1, 4.0, 0.05) var firing_animation_scale: float = 1.0
@export var firing_effect_offset: Vector2 = Vector2.ZERO
@export var projectile_scene: PackedScene
@export var burn_damage_per_tick: float = 0.0
@export var burn_tick_interval: float = 0.5
@export var burn_duration: float = 0.0
@export var burn_spread_radius: float = 0.0
@export var burn_spread_interval: float = 0.75
