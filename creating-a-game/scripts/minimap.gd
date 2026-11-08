extends Control

@export var world_radius: float = 1500.0

var player: Node2D
var traveler: Node2D


func set_targets(player_target: Node2D, traveler_target: Node2D) -> void:
	player = player_target
	traveler = traveler_target
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var map_rect := Rect2(Vector2.ZERO, size)
	draw_rect(map_rect, Color(0.035, 0.05, 0.065, 0.88), true)
	draw_rect(map_rect, Color(0.72, 0.77, 0.82, 0.9), false, 2.0)
	var center := size * 0.5
	draw_line(Vector2(center.x, 9.0), Vector2(center.x, size.y - 9.0), Color(0.24, 0.28, 0.32, 0.55), 1.0)
	draw_line(Vector2(9.0, center.y), Vector2(size.x - 9.0, center.y), Color(0.24, 0.28, 0.32, 0.55), 1.0)

	draw_string(ThemeDB.fallback_font, Vector2(8.0, 16.0), "MAP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color.WHITE)
	if is_instance_valid(player):
		draw_circle(center, 5.0, Color(0.35, 0.9, 0.57, 1.0))
		if is_instance_valid(traveler):
			var to_traveler := traveler.global_position - player.global_position
			var distance := to_traveler.length()
			var direction := to_traveler.normalized()
			var edge_radius := minf(size.x, size.y) * 0.5 - 11.0
			var marker := center + direction * minf(distance / world_radius * edge_radius, edge_radius - 7.0)
			var side := Vector2(-direction.y, direction.x)
			var marker_points := PackedVector2Array([
				marker + direction * 7.0,
				marker - direction * 5.0 + side * 5.0,
				marker - direction * 2.0,
				marker - direction * 5.0 - side * 5.0
			])
			draw_colored_polygon(marker_points, Color(1.0, 0.62, 0.18, 1.0))

	draw_circle(Vector2(14.0, size.y - 13.0), 4.0, Color(0.35, 0.9, 0.57, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(23.0, size.y - 9.0), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, Color.WHITE)
	draw_circle(Vector2(65.0, size.y - 13.0), 4.0, Color(1.0, 0.62, 0.18, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(74.0, size.y - 9.0), "TRAVELER", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10, Color.WHITE)
