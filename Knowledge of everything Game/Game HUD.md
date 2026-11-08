---
title: Game HUD
tags:
  - game/system
  - game/ui
---

# Game HUD

## Role and scene contents

The HUD is part of [[Main Scene]] and is drawn in a `CanvasLayer`, keeping it positioned in screen space. Its nodes are defined in `creating-a-game/scenes/main.tscn`:

```text
HUD (CanvasLayer)
├── Panel (PanelContainer) at (16, 16)
│   └── Stats (VBoxContainer)
│       ├── HealthLabel (Label)
│       ├── HealthBar (ProgressBar), minimum size 220 × 20
│       ├── StaminaLabel (Label)
│       ├── StaminaBar (ProgressBar), minimum size 220 × 20
│       └── TokenLabel (Label), initial text "TOKENS 0"
├── TravelerPrompt (Label), visible within 76 pixels of the traveler
└── Minimap (Control), 172 × 172, bottom-right
```

## Data flow

`creating-a-game/scripts/main.gd` connects the `PlayerController.health_changed`, `stamina_changed`, and `token_count_changed` signals when the scene is ready. It initializes the display from the player's current values, then updates each bar's maximum and value and formats its label as a rounded current/maximum pair. The token label displays the current balance, including purchases. Health changes when [[Enemy Chaser]] damages the player; stamina changes through sprint drain and regeneration in [[Player Controller]]; tokens increase from [[Token Pickup]] and decrease when spent at [[Traveler and Shop]].

The traveler prompt appears within interaction range and tells the player to press E. The minimap is drawn by `creating-a-game/scripts/minimap.gd`, centered on the player, with a 2,000-world-pixel radius (4,000-pixel diameter). It marks the player's center and the traveler's relative position. If the traveler is outside the radius, its arrow is clamped to the map edge and points toward the traveler.

## Related notes

- [[Main Scene]]
- [[Player Controller]]
- [[Enemy Chaser]]
- [[Token Pickup]]
- [[Traveler and Shop]]
