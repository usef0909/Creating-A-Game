class_name EnemyData
extends Resource

@export var max_health: float = 40.0
@export var chase_speed: float = 180.0
@export var attack_range: float = 42.0
@export var attack_damage: float = 10.0
@export_range(0, 20, 1) var attack_strength: int = 1
@export var attack_interval: float = 1.0
@export var path_desired_distance: float = 4.0
@export var target_desired_distance: float = 24.0
@export var path_max_distance: float = 64.0
@export var navigation_avoidance_enabled: bool = true
@export_range(0.0, 1.0, 0.01) var bonus_token_drop_chance: float = 0.03
@export var token_pickup_scene: PackedScene
