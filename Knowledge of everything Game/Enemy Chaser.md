---
title: Enemy Chaser
tags:
  - game/system
  - game/enemy
---

# Enemy Chaser

## Role and scene hierarchy

`creating-a-game/scripts/enemy.gd` implements `ChasingEnemy` on the root of `creating-a-game/scenes/enemy.tscn`. The scene is instanced in [[Main Scene]] and by [[Enemy Spawner]].

```text
Enemy (CharacterBody2D, groups: enemies, pushable) — scripts/enemy.gd
├── Sprite2D — res://icon.svg, red tint, scale (0.3, 0.3)
├── BurnVisual (Node2D, hidden unless burning)
│   ├── FlameLeft (Polygon2D) — orange flame overlay
│   └── FlameRight (Polygon2D) — yellow flame overlay
├── CollisionShape2D — CircleShape2D, radius 16
└── NavigationAgent2D — radius 16, avoidance enabled
```

The scene assigns `res://resources/enemy_default.tres` to its `enemy_data` export. `creating-a-game/resources/enemy_data.gd` defines `EnemyData`, which provides health, chase and attack settings, navigation distances, avoidance configuration, and the token pickup scene/drop chance. The enemy uses collision layer 2 and mask 3: it collides with the world on layer 1 and other enemies on layer 2. The player is on layer 4, outside the enemy mask, so enemy bodies do not block player movement. The player's `PushArea` detects the `pushable` group instead; see [[Player Controller]].

## Health and attack

- `creating-a-game/scripts/enemy.gd` reads its tunable values from `EnemyData`; `creating-a-game/resources/enemy_default.tres` sets the current defaults. Health starts at 40. `take_damage(amount)` clamps health at zero, emits `died`, then queues the enemy for deletion.
- The default enemy chases at 180 px/s. At 42 pixels from the player it calls `PlayerController.take_damage(attack_damage, attack_strength)` once per second; current values are damage 10 and Attack Strength 1. Leaving attack range resets the cooldown. The resource also sets path desired distance to 4, target desired distance to 24, maximum path deviation to 64, and enables avoidance. For Knight armor mitigation, see [[Knight and Armor]].
- On death, `_drop_tokens()` creates individual pickups around the enemy before it is freed. Each enemy drops 1 or 2 by default; `EnemyData.bonus_token_drop_chance` is 0.03, in which case the drop count is 3–5. `EnemyData.token_pickup_scene` selects the scene used for each drop. See [[Token Pickup]].
- [[Auto-Target Weapon]] scans the `enemies` group and hits enemies through [[Enemy Projectile]].

## Burning

`apply_burn(duration, damage_per_tick, tick_interval, spread_radius, spread_interval)` in `creating-a-game/scripts/enemy.gd` stores the effect and shows the scene's `BurnVisual`. During `_physics_process`, the sprite shifts to a pulsing orange tint, the flame overlay rotates and pulses, and burn damage is applied using `take_damage()` so ordinary enemy death and token drops remain connected. The visual is hidden and the original sprite tint restored when the effect expires.

When the spread timer elapses, a burning enemy scans the `enemies` group and applies its remaining burn time to each living, unburned enemy within the configured radius. Those enemies can spread the effect in turn. The current Ember Caster values are 1 damage per 0.5-second tick, 3 seconds initial duration, and a 90-pixel radius checked every 0.75 seconds; see [[Auto-Target Weapon#Ember Caster burn]].

## Navigation and obstacle behavior

The enemy finds the player through the `player` group. `NavigationAgent2D` uses path desired distance 4, target desired distance 24, max path deviation 64, and local avoidance. The avoidance speed limit is adjusted between chase speed and the current player-contact speed.

`_has_line_of_sight_to_player()` raycasts against world collision layer 1 while excluding the player and enemy bodies. With clear sight, the enemy steers directly toward the player and updates its navigation target as needed. If an obstacle blocks the ray, it stores the current player position as a fixed navigation goal and keeps that route until direct sight clears. This prevents target movement from repeatedly changing the selected side of the obstacle.

The navigation gap around the box in [[Main Scene]] is 32 pixels from its collision edge. The previous 16-pixel gap matched the enemy's radius exactly, leaving no movement clearance; the wider gap fixes the resulting contact jitter. The world mesh extends to ±1,000,000 so distant enemies and spawns remain on the navigation map.

## Contact pushing

`apply_push(direction, speed)` temporarily sets the enemy's desired velocity to the player's direction and current movement speed. [[Player Controller]] calls this while the player moves into the enemy's `PushArea`. There is no acceleration or residual knockback: without continued contact, the enemy resumes its normal chase. Local avoidance and enemy-to-enemy collision help keep groups separated.

## Related notes

- [[Main Scene]]
- [[Player Controller]]
- [[Enemy Spawner]]
- [[Auto-Target Weapon]]
- [[Enemy Projectile]]
- [[Token Pickup]]
- [[Knight and Armor]]
