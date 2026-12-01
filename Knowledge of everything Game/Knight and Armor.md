---
title: Knight and Armor
tags:
  - game/character
  - game/combat
  - game/system
---

# Knight and Armor

## Knight character

The character roster in `creating-a-game/scripts/menu.gd` contains Default Player and Knight. Both use `creating-a-game/resources/player_default.tres`, so their base health, movement, stamina, and sprint stats are the same. When Knight is selected, the menu stores `RunConfig.CHARACTER_KNIGHT` in the `RunConfig` autoload. `PlayerController` reads that ID on startup and enables Knight armor behavior. Armor inventory and armor offers are hidden for Default Player.

## Armor resources and equipment

`creating-a-game/resources/armor_data.gd` defines `ArmorData`: display name, designated slot, minimum and maximum resistance, price, and icon. The four editable item resources are:

| Resource | Item | Slot | Resistance range | Price |
| --- | --- | --- | --- | ---: |
| `creating-a-game/resources/armor_palisade_helm.tres` | Palisade Helm | Helmet | 1–5 | 18 |
| `creating-a-game/resources/armor_cairn_chest.tres` | Cairnplate Chestguard | Chest Plate | 1–5 | 28 |
| `creating-a-game/resources/armor_ridge_leggings.tres` | Ridgewalk Leggings | Leggings | 1–5 | 22 |
| `creating-a-game/resources/armor_stoneward_boots.tres` | Stoneward Boots | Boots | 1–5 | 15 |

Each resource points to an original SVG icon in `creating-a-game/assets/`. When `creating-a-game/scripts/main.gd` creates Knight shop stock, it duplicates each armor resource and rolls resistance uniformly within that resource's configured range. The rolled resource is held by the offer and, after purchase, by the equipped slot; relocating the Traveler generates new offers and new rolls. Prices and resistance ranges can be edited in the `.tres` files.

`PlayerController` stores four `ArmorData` references in `_armor_slots`, indexed Helmet, Chest Plate, Leggings, Boots. `equip_armor()` only accepts armor for the Knight and writes it to the armor's designated slot, replacing any existing item there. `get_armor_slots()` supplies these references to [[Weapon Inventory]].

## Damage calculation

`creating-a-game/resources/enemy_data.gd` adds editable `attack_strength`; the current `enemy_default.tres` value is 1. `creating-a-game/scripts/enemy.gd` passes both attack damage and strength to `PlayerController.take_damage()`.

For Knight attacks, `creating-a-game/scripts/player.gd` sorts equipped armor by resistance from highest to lowest. Attack Strength reduces those values in order and overflows into the next piece; a piece reduced to zero counts as broken for that attack. The remaining values are summed as Effective Resistance. Damage at or below that threshold is zero. Otherwise the divisor is `max(1, Effective Resistance / 4 - Broken Pieces)`, and damage taken is the lesser of original attack damage and `(Damage Dealt - Effective Resistance) / Divisor`. The method recalculates from unchanged equipment for each hit, so armor does not permanently wear down. Non-Knight damage is not modified.

## UI and related systems

When gameplay is active, `creating-a-game/scripts/main.gd` routes E to the Traveler shop if the player is within 76 pixels; otherwise it opens [[Weapon Inventory]]. For a Knight, the inventory includes four fixed armor slots beside the existing six numbered, draggable weapon slots. Hovering equipped armor opens a custom stats panel with item name, slot, and resistance. Armor cannot be dragged between slots; its designated slot is determined by its resource.

The Traveler shop retains three offers total. The Knight's pool contains two Blaster offers, one Ember Caster offer, and the four armor resources; stock generation shuffles the pool and chooses three. Non-Knights only see the three weapon offers. Armor purchase immediately equips and replaces the item in its slot, deducts tokens, marks that offer sold, and adds spending toward Traveler level progress. See [[Traveler and Shop]].

## Related notes

- [[Main Menu and Selection]]
- [[Player Controller]]
- [[Weapon Inventory]]
- [[Traveler and Shop]]
- [[Enemy Chaser]]
- [[Main Scene]]
