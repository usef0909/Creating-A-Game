---
title: Token Pickup
tags:
  - game/system
  - game/economy
---

# Token Pickup

## Role and scene hierarchy

Each token is an instance of `creating-a-game/scenes/token_pickup.tscn`, with behavior from `creating-a-game/scripts/token_pickup.gd` (`TokenPickup`). The scene is instantiated by [[Enemy Chaser]] when an enemy dies.

```text
TokenPickup (Area2D, collision layer 0, mask 4)
├── Visual (Polygon2D) — gold eight-sided token
└── CollisionShape2D — CircleShape2D, radius 9
```

The area watches player bodies on collision layer 4 and emits `body_entered` to its script. Each instance represents one token by default (`amount = 1`).

## Attraction and collection

The pickup finds the player through the `player` group each physics frame. When the player is alive and within 120 pixels, the token moves directly toward the player's global position at 420 pixels per second. Entering the player's body triggers `collect_tokens(amount)` on [[Player Controller]], then the pickup queues itself for deletion. The player emits `token_count_changed`, which [[Game HUD]] uses to update the visible total.

Enemies produce one pickup per dropped token, arranging pickups around their death position. The default drop is 1–2 tokens; `EnemyData.bonus_token_drop_chance` gives a 3% chance to instead drop 3–5. The pickup scene and chance are configured in `creating-a-game/resources/enemy_default.tres` through `EnemyData`.

## Related notes

- [[Enemy Chaser]]
- [[Player Controller]]
- [[Game HUD]]
- [[Main Scene]]
- [[Game Plan]]
