---
title: Player Controller
tags:
  - game/system
  - game/player
---

# Player Controller

## Role

`creating-a-game/scripts/player.gd` implements `PlayerController` on the root of [[Player Scene]]. It reads movement and sprint input, manages health and stamina, emits the HUD signals, and transfers movement to enemies when the player walks into them. Its tuning values come from the exported `PlayerData` resource assigned on the scene.

At startup, `_apply_selected_starting_weapon()` reads `RunConfig.starting_weapon_scene`, replaces the embedded weapon child with the selected scene, and preserves its `Weapon` node name and position. [[Main Menu and Selection]] sets this value before loading [[Main Scene]].

## Movement and survival

- `creating-a-game/project.godot` maps WASD to `move_left`, `move_right`, `move_up`, and `move_down`, and Left Shift to `sprint`.
- `creating-a-game/resources/player_data.gd` defines `PlayerData`, the reusable Resource schema for walking speed, sprint multiplier, health, stamina, and stamina recovery. `creating-a-game/resources/player_default.tres` is the player scene's default data asset.
- The default resource sets walking speed to 250 px/s; sprint is 1.5× while moving (375 px/s), drains stamina at 30/s, waits 1 second after sprinting stops, then regenerates at 25/s.
- If stamina reaches zero, sprint remains locked until stamina recovers to 50% of its maximum. `PlayerController._ready()` initializes health and stamina from `player_data.max_health` and `player_data.max_stamina`; the default is 100 each.
- `take_damage(amount)` reduces health, emits `health_changed`, and stops the player at zero health. `stamina_changed` reports drain and regeneration to [[Game HUD]].
- The `tokens` integer starts at zero. [[Token Pickup]] calls `collect_tokens(amount)` when the player walks into a pickup; this increases the total and emits `token_count_changed` for [[Game HUD]].
- `spend_tokens(amount)` subtracts affordable purchases and emits the same balance signal. `get_weapon_count()`, `can_equip_weapon()`, and `equip_weapon(scene)` support [[Traveler and Shop]]: the starting weapon and bought copies use the `equipped_weapons` group, and the player can hold up to six. Each new copy is attached to the player at a distinct radial offset and runs its own [[Auto-Target Weapon]] targeting and firing loop.
- `PlayerController` stores up to six weapon references in `_weapon_slots`. `get_weapon_slots()` supplies that numbered order to [[Weapon Inventory]], and `reorder_weapon_slots(from, to)` swaps slot references and recalculates each weapon's radial position. Dropping onto an occupied slot swaps both references; dropping onto an empty slot moves the weapon and leaves its old slot empty. New weapons fill the first empty slot.
- The `RunConfig` autoload also stores the selected character ID. `PlayerController._ready()` sets `is_knight` from this ID and initializes four empty armor slots. Both characters use `player_default.tres`, so Knight base stats match Default Player.
- Knight armor behavior is documented in [[Knight and Armor]]. `equip_armor()` accepts a resource only for Knight and equips it in its designated armor slot, replacing any prior item there. `take_damage(amount, attack_strength)` applies the armor resistance calculation only for Knight. Each attack recalculates resistance from unchanged equipped resources; armor does not permanently wear down.
- `creating-a-game/scripts/main.gd` connects the health, stamina, and token signals to the HUD when [[Main Scene]] starts.

## Pushing enemies without slowing the player

The `PushArea` child in [[Player Scene]] is an `Area2D` with a 26-pixel-radius circle and collision mask 2. The player body uses collision layer 4 and mask 1, so it physically collides with the box but does not get blocked by enemy bodies. Each physics frame, the controller checks bodies currently overlapping `PushArea`. It calls `apply_push(direction, current_speed)` only for a `pushable` body in front of the player's movement (dot product at least 0.25).

The enemy follows that direction at the player's current walking or sprint speed for the contact frame. Continued contact repeats the transfer; when the player stops or turns away, the enemy resumes chasing. There is no player slowdown and no lingering knockback.

## Scene connections

The player root is in the `player` group, allowing [[Enemy Chaser]] and [[Enemy Spawner]] to find it. The enabled child `Camera2D` follows the player. The attached [[Auto-Target Weapon]] selects members of the `enemies` group and fires [[Enemy Projectile]] scenes. [[Main Scene]] routes E to the traveler shop within 76 pixels of the traveler and to [[Weapon Inventory]] otherwise; Knight's inventory also displays armor slots.

## Verification

The user confirmed playtests for player movement, health, stamina, pushing, token collection and spending, buying additional weapons from the traveler, and rearranging weapons between inventory slots. The user also confirmed the Knight and armor playtest, including its inventory, armor stats hover, and centered shop offers.

## Related notes

- [[Player Scene]]
- [[Main Scene]]
- [[Main Menu and Selection]]
- [[Enemy Chaser]]
- [[Auto-Target Weapon]]
- [[Enemy Projectile]]
- [[Enemy Spawner]]
- [[Game HUD]]
- [[Token Pickup]]
- [[Traveler and Shop]]
- [[Weapon Inventory]]
- [[Knight and Armor]]
