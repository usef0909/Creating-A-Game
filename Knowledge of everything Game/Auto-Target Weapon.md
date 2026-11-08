---
title: Auto-Target Weapon
tags:
  - game/system
  - game/combat
---

# Auto-Target Weapon

## Role and scene hierarchy

`creating-a-game/scripts/weapon.gd` implements `AutoTargetWeapon` on the Blaster scene `creating-a-game/scenes/weapon.tscn` and Ember Caster scene `creating-a-game/scenes/weapon_ember.tscn`. The starting Ember Caster is instanced under the player in [[Player Scene]] at local position (30, 0), placing its pivot at the player's side. Both roots belong to the `equipped_weapons` group so [[Player Controller]] can count them toward the six-weapon limit. Each scene assigns its own `WeaponData` resource. `creating-a-game/resources/weapon_data.gd` defines weapon display name, icon, target range, fire cadence, projectile damage and scene, plus optional burn damage, tick interval, duration, spread radius, and spread interval.

```text
Weapon (Node2D) — scripts/weapon.gd
├── Visual (Polygon2D) — small dark gun shape
└── Muzzle (Marker2D) at (18, 0)
```

## Targeting and firing

- `creating-a-game/scripts/weapon.gd` reads its settings from `WeaponData` and copies the damage/effect values into each fired projectile. The Blaster resource `creating-a-game/resources/weapon_default.tres` uses `creating-a-game/assets/weapon_icon.svg`, a 400-pixel target range, 0.25-second fire interval (4 shots per second), and 15 direct damage. The Ember Caster resource `creating-a-game/resources/weapon_ember.tres` uses `creating-a-game/assets/weapon_ember_icon.svg`, the same range, a 0.65-second interval (~1.5 shots per second), and 12 direct damage.
- The weapon scans the `enemies` group and chooses the nearest living `ChasingEnemy` within the configured range of its pivot.
- It keeps that target while the target is alive and in range. It selects another closest target only after the current one dies or leaves range.
- The weapon rotates toward the target and fires at the configured interval, dealing configured direct damage per [[Enemy Projectile]]. Ember Caster shots also carry their burn settings into the projectile; on a successful hit, that projectile calls `ChasingEnemy.apply_burn()`.
- Projectiles are added to the current main scene at the muzzle's global position, so they do not inherit the player's movement transform.
- Each equipped copy has its own target and firing cadence. Both weapon scenes use `creating-a-game/scripts/weapon.gd` and `creating-a-game/scenes/projectile.tscn`, with different weapon resources and visuals. The Ember scene keeps the root node name `Weapon` so the player's startup path remains stable. The player starts with Ember Caster; [[Traveler and Shop]] offers two random Blasters and one Ember Caster in a random slot. [[Weapon Inventory]] controls slot order and radial mount position.

## Ember Caster burn

`creating-a-game/resources/weapon_ember.tres` configures 1 burn damage every 0.5 seconds for 3 seconds. Burn spread checks every 0.75 seconds and applies the source's remaining burn duration to all unburned enemies within 90 pixels. [[Enemy Chaser]] owns burn timers, applies periodic damage through its ordinary `take_damage()` path (so deaths still drop tokens), and controls the visible flame overlay. [[Enemy Projectile]] applies the burn only when its assigned target is hit.

The enemy group and health behavior are described in [[Enemy Chaser]]. Targeted damage is applied by [[Enemy Projectile]].

## Related notes

- [[Player Scene]]
- [[Player Controller]]
- [[Enemy Projectile]]
- [[Enemy Chaser]]
- [[Main Scene]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
