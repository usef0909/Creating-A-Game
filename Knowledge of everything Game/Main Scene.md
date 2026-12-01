---
title: Main Scene
tags:
  - game/scene
  - game/prototype
---

# Main Scene

## Role

`creating-a-game/scenes/main.tscn` is the gameplay scene loaded after the player completes [[Main Menu and Selection]]. The project startup scene is `creating-a-game/scenes/menu.tscn`, selected by `run/main_scene` in `creating-a-game/project.godot`. The viewport is 960 × 540 with canvas item stretching and an expanding aspect ratio. `creating-a-game/scripts/main.gd` connects player health, stamina, and token signals to the HUD, initializes health and stamina maximums from `PlayerData`, and coordinates [[Traveler and Shop]], [[Weapon Inventory]], and the minimap.

## Node hierarchy and contents

```text
Main (Node2D) — scripts/main.gd
├── NavigationRegion2D — NavigationPolygon, world bounds ±1,000,000
├── Player (instance of scenes/player.tscn) at (360, 270)
├── Box (StaticBody2D, default collision layer 1) at (500, 270)
│   ├── Visual (Polygon2D) — orange square, 64 × 64
│   └── CollisionShape2D — RectangleShape2D, 64 × 64
├── Enemy (instance of scenes/enemy.tscn) at (760, 160)
├── EnemySpawner (Node2D) — scripts/enemy_spawner.gd, enemy_scene = enemy.tscn
│   └── SpawnTimer (Timer), wait time 2 seconds
├── HUD (CanvasLayer)
│   ├── Panel (PanelContainer) at (16, 16)
│   │   └── Stats (VBoxContainer)
│   │       ├── HealthLabel (Label)
│   │       ├── HealthBar (ProgressBar), minimum size 220 × 20
│   │       ├── StaminaLabel (Label)
│   │       ├── StaminaBar (ProgressBar), minimum size 220 × 20
│   │       └── TokenLabel (Label), initial text "TOKENS 0"
│   ├── TravelerPrompt (Label), shown within interaction range
│   └── Minimap (Control), 172 × 172, tracks a 2,000-pixel radius
├── ShopUI (CanvasLayer), created from `scenes/shop_ui.tscn`
├── InventoryUI (CanvasLayer layer 11), created from `scenes/inventory_ui.tscn`
└── Traveler (runtime instance of `scenes/traveler.tscn`, spawned by `main.gd`)
```

The world navigation polygon is divided into eight connected cells. It leaves a rectangular gap around the box at x=436–564 and y=206–334. The box itself spans x=468–532 and y=238–302, leaving 32 pixels between its edge and the navigation boundary for enemy bodies to clear the obstacle. The large navigation bounds support spawning and chasing far from the initial screen. The spawner samples within the world, then checks physics clearance rather than snapping through the navigation closest-point query.

[[Game Plan]] records the intended complete game and phased roadmap; this scene is the current playable prototype.

At startup, `creating-a-game/scripts/menu.gd` on [[Main Menu and Selection]] chooses the initial player weapon and then changes to this gameplay scene.

[[Player Scene]] contains the player's body, camera, push area, and starting weapon. [[Enemy Chaser]] documents the target-following and route commitment behavior. [[Enemy Spawner]] covers ongoing single and pack spawns. The HUD remains fixed in screen space because it is a `CanvasLayer`; the shop uses its own higher-layer canvas and pauses the world while open.

## System connections

- [[Player Controller]] reads the project input map, controls the player body, and emits health and stamina signals.
- [[Main Menu and Selection]] chooses the run's character and initial weapon and transitions into this scene. Knight uses the same base player resource as Default Player and enables armor behavior through the selected character ID; see [[Knight and Armor]].
- [[Auto-Target Weapon]] finds the nearest valid enemy and creates [[Enemy Projectile]] instances.
- [[Enemy Chaser]] attacks the player, takes projectile damage, collides with other enemies, and follows the player across the navigation region.
- [[Enemy Chaser]] creates [[Token Pickup]] instances when killed; the player collects them and [[Game HUD]] displays the running total.
- [[Enemy Spawner]] finds the player through the `player` group and adds enemies to the current main scene.
- [[Game HUD]] receives the player signals through `creating-a-game/scripts/main.gd`.
- [[Traveler and Shop]] is coordinated by `creating-a-game/scripts/main.gd`; traveler position is supplied to the HUD minimap and token purchases call the player inventory and currency methods.
- `main.gd` routes E to [[Traveler and Shop]] within 76 pixels of the traveler; elsewhere it opens [[Weapon Inventory]]. Both overlays pause the world. The inventory shows armor slots only for Knight.

## Verification

The user confirmed playtests for combat, token drops and pickups, traveler shop behavior, weapon inventory, the main menu/selection flow, and the Knight armor system. The menu layout's prompt width and weapon icon sizing were corrected after playtest feedback. The headless integration check is `creating-a-game/tests/combat_smoke_test.gd`; run it with Godot using `--headless --path creating-a-game --script res://tests/combat_smoke_test.gd`. It checks enemy spawning, targeting and damage, long-distance pursuit, obstacle routes, and contact pushing.

## Related notes

- [[Player Scene]]
- [[Player Controller]]
- [[Enemy Chaser]]
- [[Enemy Spawner]]
- [[Auto-Target Weapon]]
- [[Enemy Projectile]]
- [[Token Pickup]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
- [[Knight and Armor]]
- [[Game HUD]]
