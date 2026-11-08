---
title: Enemy Projectile
tags:
  - game/system
  - game/combat
---

# Enemy Projectile

## Role and scene hierarchy

`creating-a-game/scripts/projectile.gd` implements `EnemyProjectile` on `creating-a-game/scenes/projectile.tscn`. [[Auto-Target Weapon]] creates one for each shot and assigns its locked enemy target, starting direction, direct damage, and optional burn settings from the equipped weapon's `WeaponData`.

```text
Projectile (CharacterBody2D, collision layer 0, mask 2)
├── Visual (Polygon2D) — small yellow projectile
└── CollisionShape2D — CircleShape2D, radius 6
```

## Flight and impact

- The projectile homes toward its assigned target at 700 px/s, turning toward it at rate 8.
- It expires after 3 seconds or when its target is freed or has no health.
- On collision with its assigned target, it applies direct damage and, when burn duration and tick damage are positive, calls `ChasingEnemy.apply_burn()` with the weapon's burn settings before freeing itself. Another enemy can intercept a projectile; that projectile then disappears without damaging or burning the other enemy.
- The Blaster deals 15 direct damage and does not burn. The Ember Caster deals 12 direct damage and applies the burn described in [[Auto-Target Weapon#Ember Caster burn]].
- Collision mask 2 makes projectiles interact with enemy bodies without hitting the player or the box.

See [[Auto-Target Weapon]] for target selection and firing cadence, and [[Enemy Chaser]] for enemy health and death.

## Related notes

- [[Auto-Target Weapon]]
- [[Enemy Chaser]]
- [[Main Scene]]
