---
title: Auto-Target Weapon
tags:
  - game/system
  - game/combat
---

# Auto-Target Weapon

## Role and scene hierarchy

`creating-a-game/scripts/weapon.gd` implements `AutoTargetWeapon` on the reusable `creating-a-game/scenes/weapon.tscn` scene. The weapon root is mounted as a child of the player at local position `(30, 0)`. The player supplies a selected `WeaponData` resource through `configure_weapon()`; new copies receive their data before they enter the scene tree. [[Player Controller]] maintains their order and position around the player, while [[Main Menu and Selection]] chooses the starting resource and [[Traveler and Shop]] can sell additional copies.

```text
Weapon (Node2D, group: equipped_weapons; scripts/weapon.gd)
├── WeaponVisual (Sprite2D) — resource texture, scale, rotation, and offset
├── Muzzle (Marker2D) — resource-defined firing origin
├── DamageRay (ShapeCast2D) — rectangular sweep along local +X
└── FiringEffect (AnimatedSprite2D) — resource-provided firing animation
```

`creating-a-game/resources/weapon_data.gd` defines each weapon's icon and held texture, display transform, target range, fire interval, damage, attack mode, ray width and length, projectile scene, optional burn values, and optional firing SpriteFrames. The shared weapon scene uses those values for either weapon type.

## Targeting and firing

- `creating-a-game/scripts/weapon.gd` scans the `enemies` group and selects the nearest living `ChasingEnemy` within `target_range`. It retains that target until it dies or leaves range, then chooses the next closest enemy.
- The weapon root rotates toward its locked target and fires on its resource's `fire_interval`. Each equipped copy tracks its own target and cooldown.
- **Auto Blaster** (`creating-a-game/resources/weapon_default.tres`) uses the default `PROJECTILE` attack mode, `creating-a-game/scenes/projectile.tscn`, 15 direct damage, 0.25-second interval, and 400-pixel target range. Its projectile homes toward the assigned target. See [[Enemy Projectile]].
- **Ember Caster** (`creating-a-game/resources/weapon_ember.tres`) uses the `RAYCAST` attack mode. Its `DamageRay` is a width-capable `ShapeCast2D`: a thin rectangle sweeps from the muzzle along local +X. Resource width is 30 pixels; length is 400 pixels (the `WeaponData` default). It uses collision mask 2, allows up to 64 results, and applies direct damage to every living enemy intersecting the sweep on each shot. The existing target selection and lock behavior remains the same.
- Ember Caster currently deals 12 direct damage at a 2-second interval. Its `target_range` remains the 400-pixel `WeaponData` default. Its sweep also carries the burn settings described below.

## Ember Caster firing animation

`weapon_ember.tres` contains the Ember Caster's `Fire Breath` `SpriteFrames` resource, built from the PVFX `fire/fire-breath/lit/grid/sprite-sheet.png` atlas. The current resource has 22 atlas frames, runs at 11 frames per second, and is set to loop. `AutoTargetWeapon._apply_weapon_data()` assigns those frames to `FiringEffect`; when the weapon fires, `_play_firing_animation()` resets to frame 0 and plays `Fire Breath`.

The `FiringEffect` node is positioned at the resource muzzle `(33, 0)` and drawn over `WeaponVisual` with `z_index = 1`. Its centered-frame offset `(72, -2)` aligns the sheet pivot `(8, 50)` with the muzzle. The animation is authored through `SpriteFrames` and the `AnimatedSprite2D` node; the weapon script only assigns and starts it. Because the resource animation currently loops, the `animation_finished` handler does not fire during normal looping playback; the weapon does not currently hide the effect when its target leaves range.

## Ember Caster burn

`weapon_ember.tres` configures 1 burn damage every 0.5 seconds for 3 seconds, with spread checked every 0.75 seconds within 90 pixels. `ChasingEnemy` in `creating-a-game/scripts/enemy.gd` owns the burn timers and visual, applies periodic damage through `take_damage()` (preserving death and token drops), and spreads remaining burn time to nearby unburned enemies. Ember's ray attack applies burn to every enemy it hits; projectile burn application remains supported by [[Enemy Projectile]].

## Related notes

- [[Player Scene]]
- [[Player Controller]]
- [[Enemy Projectile]]
- [[Enemy Chaser]]
- [[Main Scene]]
- [[Main Menu and Selection]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
