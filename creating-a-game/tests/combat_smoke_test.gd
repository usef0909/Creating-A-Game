extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate()
	root.add_child(main)
	current_scene = main
	await physics_frame
	await physics_frame

	var player := current_scene.get_node("Player") as PlayerController
	var spawner := current_scene.get_node("EnemySpawner") as EnemySpawner
	spawner.spawn_timer.stop()
	var initial_enemies := get_nodes_in_group("enemies")
	if initial_enemies.size() < 2:
		_fail("Spawner did not add an enemy after navigation synchronization.")
		return
	spawner.group_spawn_chance = 1.0
	var positions_before_pack: Array[Vector2] = []
	for enemy in get_nodes_in_group("enemies"):
		positions_before_pack.append(enemy.global_position)
	var before_pack := get_nodes_in_group("enemies").size()
	spawner._try_spawn_wave()
	var enemies_after_pack := get_nodes_in_group("enemies")
	var spawned_pack: Array[Node] = []
	for enemy in enemies_after_pack:
		if not positions_before_pack.has(enemy.global_position):
			spawned_pack.append(enemy)
	var spawned_pack_size := enemies_after_pack.size() - before_pack
	if spawned_pack_size < 5 or spawned_pack_size > 7:
		_fail("Group spawner did not create a pack of 5 to 7 enemies.")
		return
	var enemy_collision := (load("res://scenes/enemy.tscn") as PackedScene).instantiate() as ChasingEnemy
	if (enemy_collision.collision_mask & 2) == 0:
		_fail("Enemy collision mask does not include other enemies.")
		enemy_collision.free()
		return
	enemy_collision.free()
	for first_index in spawned_pack.size():
		for second_index in range(first_index + 1, spawned_pack.size()):
			if spawned_pack[first_index].global_position.distance_to(spawned_pack[second_index].global_position) > 180.0:
				_fail("Spawned pack members were too spread out to be considered one group.")
				return

	var spawned_within_limits := false
	for enemy in initial_enemies:
		if enemy.global_position.distance_to(Vector2(760, 160)) < 0.1:
			continue
		var spawn_distance := player.global_position.distance_to(enemy.global_position)
		if spawn_distance >= spawner.minimum_spawn_distance and spawn_distance <= spawner.maximum_spawn_distance:
			spawned_within_limits = true
	if not spawned_within_limits:
		_fail("Spawned enemy was outside the configured spawn distance.")
		return

	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	await physics_frame

	player.global_position = Vector2(5000, 5000)
	var weapon := player.get_node("Weapon") as AutoTargetWeapon
	var farther_enemy := _add_enemy(Vector2(5300, 5000))
	var target_enemy := _add_enemy(Vector2(5200, 5000))
	await physics_frame
	await physics_frame
	if weapon.current_target != target_enemy:
		_fail("Weapon did not acquire the closest enemy.")
		return

	var closer_later_enemy := _add_enemy(Vector2(5100, 5100))
	await physics_frame
	if weapon.current_target != target_enemy:
		_fail("Weapon switched targets before the current target died or left range.")
		return

	var target_wait := 0.0
	while is_instance_valid(target_enemy) and target_enemy.health > 0.0 and target_wait < 2.0:
		await create_timer(0.1).timeout
		target_wait += 0.1
	if is_instance_valid(target_enemy) and target_enemy.health > 0.0:
		_fail("Projectiles did not defeat the locked target.")
		return
	await physics_frame
	if weapon.current_target != closer_later_enemy:
		_fail("Weapon did not acquire the next closest target after defeating its target.")
		return

	farther_enemy.queue_free()
	closer_later_enemy.queue_free()
	await physics_frame
	player.global_position = Vector2(5000, 5000)
	var distant_enemy := _add_enemy(Vector2(5800, 5000))
	distant_enemy.enemy_data.chase_speed = 180.0
	await physics_frame
	await physics_frame
	var far_start := distant_enemy.global_position
	await create_timer(1.0).timeout
	if distant_enemy.global_position.distance_to(far_start) < 100.0:
		_fail("Enemy did not make progress toward the player beyond the original arena bounds.")
		return

	distant_enemy.queue_free()
	await physics_frame
	player.global_position = Vector2(0, 270)
	var obstacle_enemy := _add_enemy(Vector2(1000, 270))
	obstacle_enemy.enemy_data.chase_speed = 180.0
	await physics_frame
	await physics_frame
	var path := obstacle_enemy.navigation_agent.get_current_navigation_path()
	var routes_around_box := false
	for point in path:
		if point.x >= 436.0 and point.x <= 564.0 and (point.y <= 206.0 or point.y >= 334.0):
			routes_around_box = true
	if not routes_around_box:
		_fail("Enemy path did not route around the box obstacle.")
		return
	var locked_goal := obstacle_enemy.navigation_agent.target_position
	player.global_position = Vector2(0, 300)
	await create_timer(0.35).timeout
	if obstacle_enemy.navigation_agent.target_position != locked_goal:
		_fail("Enemy changed its route goal while the box still blocked line of sight.")
		return
	player.global_position = Vector2(0, 400)
	await physics_frame
	await physics_frame
	if obstacle_enemy.navigation_agent.target_position != player.global_position:
		_fail("Enemy did not resume tracking after line of sight cleared.")
		return

	obstacle_enemy.queue_free()
	await physics_frame
	player.global_position = Vector2(5000, 5000)
	var push_enemy := _add_enemy(Vector2(5048, 5000))
	push_enemy.health = 1000.0
	var player_start := player.global_position
	var enemy_start := push_enemy.global_position
	Input.action_press("move_right")
	await create_timer(0.4).timeout
	Input.action_release("move_right")
	if player.global_position.x - player_start.x < 80.0:
		print("DEBUG player_start=", player_start, " player_now=", player.global_position, " player_velocity=", player.velocity, " enemy_start=", enemy_start, " enemy_now=", push_enemy.global_position, " enemy_velocity=", push_enemy.velocity)
		_fail("Player movement slowed while pushing an enemy.")
		return
	if push_enemy.global_position.x - enemy_start.x < 60.0:
		_fail("The enemy did not move along with the walking player on contact.")
		return

	print("PASS: spawn bounds and packs, enemy collision, target lock/damage/reselection, long-distance chase, clear route around box, route-goal commitment, and full-speed contact pushing")
	quit(0)


func _add_enemy(position: Vector2) -> ChasingEnemy:
	var enemy := (load("res://scenes/enemy.tscn") as PackedScene).instantiate() as ChasingEnemy
	enemy.enemy_data = enemy.enemy_data.duplicate() as EnemyData
	enemy.enemy_data.chase_speed = 0.0
	enemy.enemy_data.attack_range = 0.0
	enemy.enemy_data.attack_damage = 0.0
	current_scene.add_child(enemy)
	enemy.global_position = position
	return enemy


func _fail(message: String) -> void:
	push_error("FAIL: " + message)
	quit(1)
