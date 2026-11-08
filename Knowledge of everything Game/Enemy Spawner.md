---
title: Enemy Spawner
tags:
  - game/system
  - game/enemy
---

# Enemy Spawner

## Role and scene hierarchy

`creating-a-game/scripts/enemy_spawner.gd` implements `EnemySpawner` on the `EnemySpawner` child of [[Main Scene]]. Its exported `enemy_scene` points to `creating-a-game/scenes/enemy.tscn`.

```text
EnemySpawner (Node2D) — scripts/enemy_spawner.gd
└── SpawnTimer (Timer), 2-second interval
```

## Spawn behavior

- The spawner waits until the world navigation map has synchronized, starts its timer, and immediately attempts a spawn.
- It samples positions 280–460 pixels from the player. A 20-pixel circle physics query rejects positions that overlap the world or existing enemies; pack members are kept at least 40 pixels apart. This avoids snapping candidates through the expanded navigation map's closest-point query.
- Single enemies spawn most of the time. Each 2-second wave has a 15% chance of containing 5–7 enemies clustered around a shared point. The spawn center is selected so the entire pack remains within the minimum and maximum spawn distances.
- The live `enemies` group is capped at 30, including the starting enemy. If a complete pack cannot be placed or would exceed the cap, that wave is skipped and retried at the next timer tick.
- Spawned enemies join the main scene, find the player through the `player` group, and use the navigation mesh described in [[Enemy Chaser]].

## Related notes

- [[Main Scene]]
- [[Enemy Chaser]]
- [[Player Controller]]
