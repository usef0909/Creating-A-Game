---
title: Traveler and Shop
tags:
  - game/system
  - game/economy
  - game/ui
---

# Traveler and Shop

## Scene connections

`creating-a-game/scripts/main.gd` coordinates the traveling merchant with [[Player Controller]], [[Game HUD]], and [[Auto-Target Weapon]]. `creating-a-game/scenes/main.tscn` contains the HUD, minimap, and shop canvas. The controller instantiates `creating-a-game/scenes/traveler.tscn` in the world and `creating-a-game/scenes/shop_ui.tscn` as a screen-space overlay.

```text
Main (Node2D) — scripts/main.gd
├── HUD (CanvasLayer)
│   ├── Panel — health, sprint, and token stats
│   ├── TravelerPrompt (Label)
│   └── Minimap (instance of scenes/minimap.tscn)
├── ShopUI (instance of scenes/shop_ui.tscn, CanvasLayer layer 10)
└── Traveler (runtime instance of scenes/traveler.tscn)
    ├── Coat (Polygon2D)
    ├── Pack (Polygon2D)
    ├── Head (Polygon2D)
    ├── Hat (Polygon2D)
    └── Name (Label)
```

The traveler scene's script, `creating-a-game/scripts/traveler.gd`, adds the world object to the `travelers` group. It has no collision body; `main.gd` checks its distance to the player directly.

`creating-a-game/scenes/shop_ui.tscn` contains the `ShopUI` CanvasLayer root; `creating-a-game/scripts/shop_ui.gd` creates its controls when the scene enters the tree:

```text
ShopUI (CanvasLayer, layer 10, PROCESS_MODE_ALWAYS)
└── Interface (Control, runtime-created)
    ├── Dimmer (ColorRect)
    └── CenterPanel (PanelContainer)
        └── VBoxContainer
            ├── Header (title and token balance)
            ├── Traveler level label
            ├── ProgressBar and progress label
            ├── Offers (HBoxContainer with three offer cards)
            └── Footer (Leave button)
```

Each offer card contains that offer's weapon icon, name, direct damage, fire rate, and purchase button. Ember Caster cards also show burn damage, duration, and spread radius. The scene uses runtime-built controls so one shop component can refresh its displayed stock without replacing the scene.

## Finding and opening the shop

On startup, `main.gd` places the traveler at a random angle and distance of 1,800–2,800 world pixels from the player. The HUD's `Minimap` tracks both positions. Within 76 pixels, the prompt says to press E; pressing E opens the shop and pauses the `SceneTree`. The shop canvas uses `PROCESS_MODE_ALWAYS`, so its controls remain interactive while the world is paused.

`creating-a-game/scenes/minimap.tscn` is a 172 × 172 Control that covers a 2,000-pixel radius (4,000-pixel diameter) around the player, wider than the 960 × 540 game view. `creating-a-game/scripts/minimap.gd` draws the player at the center and a directional traveler marker relative to the player's position. When the traveler is beyond the map radius, the marker stays at the edge and points toward him.

```text
Minimap (Control, scripts/minimap.gd, world_radius = 2,000)
└── No child nodes; the background, border, player marker, traveler arrow, and legend are drawn by `_draw()`
```

## Offers, purchases, and progression

`creating-a-game/scripts/shop_ui.gd` builds the paused shop interface at runtime: three offer cards, the current token balance, traveler level, a progress bar, and a Leave button. `creating-a-game/scripts/main.gd` creates two Blaster offers and one Ember Caster offer in a randomly selected slot whenever traveler stock refreshes. Each card reads its own `WeaponData`, so the icon and stats match what is equipped on purchase. Blasters use `creating-a-game/assets/weapon_icon.svg` and cost a random 10–20 tokens. Ember Caster uses `creating-a-game/assets/weapon_ember_icon.svg` and costs a random 20–30 tokens. Fire rate is displayed as `1 / fire_interval`.

Buying an available, affordable offer while under the weapon limit calls `PlayerController.equip_weapon()` with that offer's weapon scene and `spend_tokens()`. The player can have at most six children in the `equipped_weapons` group, including the starting weapon. Each purchase adds an independently targeting and firing weapon copy, deducts the price, marks that slot sold, and adds the spent amount to traveler progress. The buttons disable when the player cannot afford an item or has reached the weapon limit. The player starts with Ember Caster; Blaster copies are obtained from the traveler.

The traveler starts at level 1. The first level-up requires 20 tokens spent; each next level requires 10 more than the previous level (30, 40, and so on). Progress beyond a level threshold carries into the next bar. Level and partial progress are held by `main.gd`, so they persist when the traveler is replaced during the run.

Currently, level and progress are displayed and persist, but level does not change the offer pool or prices yet; every refresh keeps two random-price Blasters and one random-price Ember Caster.

Selecting Leave hides the shop, resumes the world, removes the current traveler, and spawns a replacement at a new location at least 300 pixels from the previous merchant when a new sampled position allows. The replacement receives three refreshed offers and newly randomized prices. Traveler level and progress remain intact.

## Related notes

- [[Main Scene]]
- [[Game HUD]]
- [[Player Controller]]
- [[Player Scene]]
- [[Auto-Target Weapon]]
- [[Token Pickup]]
- [[Game Plan]]
