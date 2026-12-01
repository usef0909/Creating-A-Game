---
title: Player Scene
tags:
  - game/scene
  - game/player
---

# Player Scene

## Role and hierarchy

`creating-a-game/scenes/player.tscn` is the reusable player scene instanced by [[Main Scene]]. The root `CharacterBody2D` uses `creating-a-game/scripts/player.gd` (`PlayerController`) and belongs to the `player` group.

```text
Player (CharacterBody2D, group: player; collision layer 4, mask 1)
├── Sprite2D (AnimatedSprite2D) — walk frames for the default character
├── KnightSprite (Sprite2D) — shown only for Knight
├── CollisionShape2D — CircleShape2D, radius 20
├── Camera2D — enabled
├── PushArea (Area2D, collision layer 0, mask 2)
│   └── CollisionShape2D — CircleShape2D, radius 26
└── Weapon (instance of scenes/weapon.tscn) at local position (30, 0)
```

The root scene assigns `res://resources/player_default.tres` to the `player_data` export. This `PlayerData` resource is defined by `creating-a-game/resources/player_data.gd` and supplies movement, health, and stamina tuning used by [[Player Controller]]. The player body collides with world layer 1, including the box, and ignores enemy layer 2 so enemies do not reduce player movement. `PushArea` detects enemies in front of the player's movement and transfers the player's current speed while contact continues; see [[Player Controller]] and [[Enemy Chaser]]. The camera follows the player, while [[Game HUD]] remains screen-fixed in its separate `CanvasLayer` in [[Main Scene]].

The embedded `Weapon` node uses the shared `creating-a-game/scenes/weapon.tscn` scene. `creating-a-game/scripts/player.gd` configures that node with `RunConfig.starting_weapon_data` during `_ready()`; [[Main Menu and Selection]] chooses the resource before a run. Weapons use shared targeting code but select projectile or ray behavior from their resource; see [[Auto-Target Weapon]] and [[Enemy Projectile]]. Purchases from [[Traveler and Shop]] can add Blaster or Ember Caster instances at distinct radial offsets, up to six total. [[Weapon Inventory]] uses those numbered slots as the holding order; rearranging slots also changes the corresponding weapons' radial positions around this player root.

## Related notes

- [[Main Scene]]
- [[Main Menu and Selection]]
- [[Player Controller]]
- [[Auto-Target Weapon]]
- [[Enemy Projectile]]
- [[Enemy Chaser]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
