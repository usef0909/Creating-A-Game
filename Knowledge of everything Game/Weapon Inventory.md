---
title: Weapon Inventory
tags:
  - game/system
  - game/player
  - game/ui
---

# Weapon Inventory

## Scene and UI

`creating-a-game/scenes/inventory_ui.tscn` adds an `InventoryUI` CanvasLayer (layer 11) under [[Main Scene]]. `creating-a-game/scripts/inventory_ui.gd` builds the paused overlay at runtime. It always shows a 3-by-2 grid of six numbered weapon slots, weapon icon and name for occupied slots, and a close button. Empty weapon slots are labeled `EMPTY`. Knight runs also show four armor slots; Default Player does not.

```text
InventoryUI (CanvasLayer, layer 11, PROCESS_MODE_ALWAYS)
└── Control (full-screen, runtime-created)
    ├── ColorRect (dimmer)
    ├── PanelContainer (center panel)
    │   └── VBoxContainer
    │       ├── HBoxContainer (title and close hint)
    │       ├── Label (drag instruction)
    │       ├── HBoxContainer (content row)
    │       │   ├── GridContainer (3 columns × 2 rows)
    │       │   │   └── Six numbered PanelContainers, scripted by scripts/inventory_slot.gd
    │       │   └── Armor column (Knight only): heading and 2-by-2 slot GridContainer
    │       └── HBoxContainer (Close button)
    └── PanelContainer (custom armor stats popup, shown on hover)
```

Each slot is a numbered `PanelContainer` with its own behavior from `creating-a-game/scripts/inventory_slot.gd`. It starts a drag only when occupied and accepts drops from another slot.

## Input and weapon order

`creating-a-game/scripts/main.gd` handles E while gameplay is active. Within 76 pixels of the traveler, E opens [[Traveler and Shop]]; otherwise it opens this inventory. Opening the inventory pauses the scene tree. The overlay runs while paused and closes with E, Escape, or its Close button.

For Knight, `inventory_ui.gd` adds four designated armor slots beside the weapon grid. Armor cannot be dragged between slots; its resource determines its slot. Hovering equipped armor displays a custom popup with the item name, slot, and resistance. The popup is a sibling of the center panel inside the full-screen Control and is positioned beside the hovered slot, clamped to the viewport.

`creating-a-game/scripts/player.gd` stores weapon references in a six-entry `_weapon_slots` array. It initializes the order from player children in the `equipped_weapons` group and fills unused entries with empty slots. The starting weapon occupies slot 1. The slot number is also the weapon's holding position: weapon roots sit 30 pixels from the player at an angle determined by the slot index around six positions.

When a weapon is dropped onto an occupied slot, `inventory_slot.gd` emits the source and target indices. `main.gd` passes them to `PlayerController.reorder_weapon_slots()`, which swaps the references and updates weapon positions. Dropping onto an empty slot moves the weapon there and leaves the original slot empty. [[Traveler and Shop]] adds purchased weapons to the first empty slot; the six-slot maximum includes the starting weapon.

## Connections

- [[Player Controller]] owns the slot array and repositions equipped weapon instances.
- [[Auto-Target Weapon]] instances keep their independent targeting and firing behavior when moved between slots.
- [[Player Scene]] supplies the starting weapon and player root where weapon slots are positioned.
- [[Main Scene]] routes E between this inventory and the traveler shop.
- [[Traveler and Shop]] can add weapons to the same six slots.
- [[Knight and Armor]] describes the Knight-only armor slots, resistance hover stats, and designated equipment behavior.
