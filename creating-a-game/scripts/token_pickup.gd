extends Area2D

@export var amount: int = 1
@export var attraction_radius: float = 120.0
@export var attraction_speed: float = 420.0


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if not is_instance_valid(player) or player.is_dead:
		return

	if global_position.distance_squared_to(player.global_position) > attraction_radius * attraction_radius:
		return

	global_position = global_position.move_toward(player.global_position, attraction_speed * delta)


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		(body as PlayerController).collect_tokens(amount)
		queue_free()
