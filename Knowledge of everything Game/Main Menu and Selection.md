---
title: Main Menu and Selection
tags:
  - game/ui
  - game/flow
---

# Main Menu and Selection

## Startup scene and hierarchy

`creating-a-game/project.godot` sets `res://scenes/menu.tscn` as `run/main_scene`. The scene contains a single full-screen `MainMenu` Control with `creating-a-game/scripts/menu.gd`; the script builds each page at runtime. The menu page contains only the Play, Characters, and Weapons buttons.

```text
MainMenu (Control, scripts/menu.gd)
├── Background (ColorRect, runtime-created)
└── ContentRoot (Control, runtime-created; replaced on page changes)
    ├── Main page: CenterContainer → VBoxContainer → three menu buttons
    └── Browse/selection pages: MarginContainer → VBoxContainer
        ├── Page heading
        ├── Selected model and details panel, or an unselected prompt
        ├── Play button (selection pages only)
        └── Centered model roster along the bottom
```

## Flow and input

- **Play** opens character selection with no character selected. The roster contains Default Player and Knight. Selecting one displays its model, current stats, and ability in the top panel; both characters use `player_default.tres` and therefore share the same base stats. Knight's displayed ability describes armor; see [[Knight and Armor]]. The Play button between the details and roster advances to weapon selection.
- Weapon selection lists Auto Blaster and Ember Caster. Selecting either updates the top panel with its icon, damage, fire rate, range, and automatic targeting ability. Ember Caster also displays its burn and spread effect. Play starts [[Main Scene]] with the selected weapon.
- **Characters** and **Weapons** open browse pages with the same top details and bottom roster arrangement, but without the Play button. The first item is displayed initially, and clicking a roster item changes the details.
- Escape from either browse page or character selection returns to the main menu. Escape from weapon selection returns to character selection.

Character stats come from `creating-a-game/resources/player_default.tres`, and weapon details come from `creating-a-game/resources/weapon_default.tres` and `creating-a-game/resources/weapon_ember.tres`; the menu does not maintain duplicate base-stat definitions. `RunConfig` stores the selected character ID and starting `WeaponData` resource. `PlayerController` uses the character ID to enable Knight armor, while Default Player remains without armor slots.

## Starting weapon connection

`creating-a-game/scripts/run_config.gd` is registered as the `RunConfig` autoload and stores the selected character ID and starting `WeaponData`. The character defaults to Default Player; the weapon defaults to Ember Caster so opening the gameplay scene directly still has a valid weapon. Before changing to gameplay, `menu.gd` sets both choices. `PlayerController._apply_selected_starting_weapon()` configures the player scene's existing `Weapon` child with the selected resource. That shared scene and its resource-driven attack mode are described in [[Auto-Target Weapon]] and [[Weapon Inventory]].

## Verification

The user confirmed the menu and selection-screen playtest after the prompt width and weapon icon sizing were corrected.

## Related notes

- [[Main Scene]]
- [[Player Scene]]
- [[Player Controller]]
- [[Auto-Target Weapon]]
- [[Knight and Armor]]
