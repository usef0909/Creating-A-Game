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
├── Sprite2D — res://icon.svg, scale (0.35, 0.35)
├── CollisionShape2D — CircleShape2D, radius 20
├── Camera2D — enabled
├── PushArea (Area2D, collision layer 0, mask 2)
│   └── CollisionShape2D — CircleShape2D, radius 26
└── Weapon (instance of scenes/weapon_ember.tscn) at local position (30, 0)
```

The root scene assigns `res://resources/player_default.tres` to the `player_data` export. This `PlayerData` resource is defined by `creating-a-game/resources/player_data.gd` and supplies movement, health, and stamina tuning used by [[Player Controller]]. The player body collides with world layer 1, including the box, and ignores enemy layer 2 so enemies do not reduce player movement. `PushArea` detects enemies in front of the player's movement and transfers the player's current speed while contact continues; see [[Player Controller]] and [[Enemy Chaser]]. The camera follows the player, while [[Game HUD]] remains screen-fixed in its separate `CanvasLayer` in [[Main Scene]].

The player starts with the side-mounted Ember Caster (`creating-a-game/scenes/weapon_ember.tscn`), which uses the shared `creating-a-game/scripts/weapon.gd` targeting behavior and launches [[Enemy Projectile]] scenes toward its locked target. Its root keeps the node name `Weapon` because `creating-a-game/scripts/main.gd` reads the player's starting weapon through `$Player/Weapon`. Purchases from [[Traveler and Shop]] can add either Blaster or Ember Caster instances at distinct radial offsets, up to six total. [[Weapon Inventory]] uses those numbered slots as the holding order; rearranging slots also changes the corresponding weapons' radial positions around this player root.

## Related notes

- [[Main Scene]]
- [[Player Controller]]
- [[Auto-Target Weapon]]
- [[Enemy Projectile]]
- [[Enemy Chaser]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
