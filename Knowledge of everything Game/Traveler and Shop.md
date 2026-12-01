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
            ├── Offers (centered HBoxContainer with three offer cards)
            └── Footer (Relocate and Leave buttons)
```

Each weapon offer card contains its icon, name, direct damage, fire rate, and purchase button. Ember Caster cards also show burn damage, duration, and spread radius. Knight armor offer cards show armor icon, item name, designated slot, resistance, and token price. The three cards are centered in the row. The scene uses runtime-built controls so one shop component can refresh its displayed stock without replacing the scene.

## Finding and opening the shop

On startup, `main.gd` places the traveler at a random angle and distance of 1,800–2,800 world pixels from the player. The HUD's `Minimap` tracks both positions. Within 76 pixels, the prompt says to press E; pressing E opens the shop and pauses the `SceneTree`. The shop canvas uses `PROCESS_MODE_ALWAYS`, so its controls remain interactive while the world is paused.

`creating-a-game/scenes/minimap.tscn` is a 172 × 172 Control that covers a 2,000-pixel radius (4,000-pixel diameter) around the player, wider than the 960 × 540 game view. `creating-a-game/scripts/minimap.gd` draws the player at the center and a directional traveler marker relative to the player's position. When the traveler is beyond the map radius, the marker stays at the edge and points toward him.

```text
Minimap (Control, scripts/minimap.gd, world_radius = 2,000)
└── No child nodes; the background, border, player marker, traveler arrow, and legend are drawn by `_draw()`
```

## Offers, purchases, and progression

`creating-a-game/scripts/shop_ui.gd` builds the paused shop interface at runtime: three centered offer cards, the current token balance, traveler level, a progress bar, and Relocate and Leave buttons. `creating-a-game/scripts/main.gd` builds the offer pool when a Traveler spawns. All runs have two Blaster entries (each priced at a random 10–20 tokens) and one Ember Caster entry (random 20–30 tokens). A Knight's pool also includes one offer for each of the four armor resources; the script duplicates each resource and rolls resistance within its configured 1–5 range. It shuffles the pool and selects exactly three offers. Therefore a Knight may see any mix of weapon and armor items, but never more than three offers. See [[Knight and Armor]] for armor resources, prices, and damage mitigation.

Buying an available, affordable weapon offer while under the weapon limit calls `PlayerController.equip_weapon()` with that offer's weapon scene and `spend_tokens()`. The player can have at most six children in the `equipped_weapons` group, including the starting weapon. Each purchase adds an independently targeting and firing weapon copy. Buying an armor offer equips the duplicated `ArmorData` in its designated slot; a new purchase replaces the currently equipped armor in that slot. Armor offers are only in the Knight pool. Both purchase types deduct the offer's price, mark that slot sold, and add the amount spent to traveler progress. Weapon buttons also disable at the six-weapon limit. The player chooses either weapon as the run's starting weapon in [[Main Menu and Selection]].

The traveler starts at level 1. The first level-up requires 20 tokens spent; each next level requires 10 more than the previous level (30, 40, and so on). Progress beyond a level threshold carries into the next bar. Level and partial progress are held by `main.gd`, so they persist when the traveler is replaced during the run.

Currently, level and progress are displayed and persist, but level does not change the offer pool or prices.

Selecting **Leave** hides the shop and resumes the world; the Traveler and remaining stock stay where they are. Selecting **Relocate** closes the shop, resumes the world, removes the current traveler, and spawns a replacement at a new location at least 300 pixels from the previous merchant when a new sampled position allows. The replacement rerolls its three offers, including new armor resistance rolls for Knight offers. Traveler level and progress remain intact.

## Related notes

- [[Main Scene]]
- [[Game HUD]]
- [[Player Controller]]
- [[Weapon Inventory]]
- [[Knight and Armor]]
- [[Player Scene]]
- [[Auto-Target Weapon]]
- [[Token Pickup]]
- [[Game Plan]]
