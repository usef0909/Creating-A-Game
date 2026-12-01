---
title: Enemy Projectile
tags:
  - game/system
  - game/combat
---

# Enemy Projectile

## Role and scene hierarchy

`creating-a-game/scripts/projectile.gd` implements `EnemyProjectile` on `creating-a-game/scenes/projectile.tscn`. [[Auto-Target Weapon]] instantiates this scene only for weapons using projectile attack mode and assigns its locked target, starting direction, direct damage, and optional burn settings from `WeaponData`.

```text
Projectile (CharacterBody2D, collision layer 0, mask 2)
├── Visual (Polygon2D) — small yellow projectile
└── CollisionShape2D — CircleShape2D, radius 6
```

## Flight and impact

- The projectile homes toward its assigned target at 700 px/s, turning toward it at rate 8.
- It expires after 3 seconds or when its target is freed or has no health.
- On collision with its assigned target, it applies direct damage and, when burn duration and tick damage are positive, calls `ChasingEnemy.apply_burn()` with the weapon's burn settings before freeing itself. Another enemy can intercept a projectile; that projectile then disappears without damaging or burning the other enemy.
- Auto Blaster deals 15 direct damage and does not burn. Ember Caster currently uses a `ShapeCast2D` attack instead, but projectile behavior remains available to any `WeaponData` configured for projectile mode.
- Collision mask 2 makes projectiles interact with enemy bodies without hitting the player or the box.

See [[Auto-Target Weapon]] for attack-mode selection, targeting, ray attacks, and the Ember Caster firing animation; see [[Enemy Chaser]] for enemy health, burn, and death behavior.

## Related notes

- [[Auto-Target Weapon]]
- [[Enemy Chaser]]
- [[Main Scene]]
