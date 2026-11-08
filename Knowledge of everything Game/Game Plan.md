---
title: Game Plan
aliases:
  - Game Design Document
tags:
  - game/design
  - game/roadmap
---

# Game Design Document

> [!note] Design intent
> This note records the planned game direction and roadmap. It describes intended future systems; use the linked scene and system notes to check what is implemented in the current project.

## 1. Game Overview

A 2D, top-down, wave-based roguelike focused on exploration, automatic weapon combat, procedural world generation and long-term character progression.

The player selects a character, starting weapon and difficulty before entering an infinite procedurally generated world. They explore different biomes, fight increasingly difficult enemies, collect tokens, purchase equipment and eventually hunt down four powerful bosses.

After defeating all four bosses, the player completes the run but can choose to continue playing in endless mode.

Progression continues between runs through permanent character upgrades and a DNA system that allows characters to inherit abilities and stat bonuses from other characters.

The game takes inspiration from roguelikes such as Brotato while developing its own systems for exploration, character customisation and progression.

---

## 2. Starting a Run

Before beginning a run, the player selects:

- **Character:** Determines starting stats, unique abilities and special DNA.
- **Weapon:** Determines the player's starting weapon.
- **Difficulty:** Determines enemy strength, spawn rates and overall challenge.

Each character has different strengths, weaknesses and mechanics that encourage different playstyles.

The player begins the run with their selected character and weapon.

---

## 3. Characters

Each character has their own:

- Base statistics.
- Unique abilities or mechanics.
- Starting advantages and disadvantages.
- Special DNA strand.
- Permanent progression system.

Characters should feel mechanically distinct rather than simply having different starting statistics.

### Character progression

After completing a run, the player earns XP for the character they used.

This XP can be spent on permanent upgrades, including:

- Increasing base statistics.
- Improving existing abilities.
- Unlocking additional ability effects.
- Improving character-specific bonuses.

These upgrades persist between runs.

---

## 4. Infinite Procedural World

The game takes place in an effectively infinite, procedurally generated 2D world.

The world uses Perlin noise and chunk-based generation to create different biomes and environments as the player explores.

### Chunk-based generation

The world is divided into smaller chunks.

- Chunks are generated as the player approaches unexplored areas.
- Nearby chunks are loaded before the player reaches them.
- Distant chunks are unloaded to conserve memory.
- Previously explored areas can be regenerated consistently.
- Important gameplay changes are saved when necessary.

### World generation

Each run receives its own world seed.

The seed determines the procedural generation of the world, allowing the same world to be reproduced using the same seed.

Multiple noise layers can determine:

- Biome distribution.
- Temperature.
- Moisture.
- Terrain elevation.
- Environmental variation.

### Biomes

The world contains multiple distinct biomes, each with its own:

- Terrain and environmental appearance.
- Enemy types.
- Enemy spawning rules.
- Environmental hazards.
- Unique atmosphere.

Potential biomes include:

- Forest.
- Desert.
- Tundra.
- Volcanic region.

Biome boundaries should feel natural rather than appearing as completely random patches.

Enemies spawn according to the biome they inhabit.

---

## 5. Combat System

Combat is primarily automatic.

The player moves around the world while their equipped weapons automatically identify, target and attack nearby enemies.

The player focuses on movement, positioning, avoiding attacks and managing their equipment.

### Enemy health

Every enemy has its own health and combat behaviour.

Enemies can have different characteristics, including:

- Movement speed.
- Health.
- Damage.
- Attack range.
- Attack patterns.
- Special abilities.

Enemies should have distinct behaviours rather than simply differing in appearance and statistics.

### Enemy AI

Enemies should be capable of pursuing the player and navigating around obstacles throughout the procedurally generated world.

---

## 6. Enemy Spawning and Waves

There are two simultaneous enemy spawning systems.

### Continuous enemy spawning

Regular enemies spawn continuously throughout the run.

- Enemy types depend on the current biome.
- Spawn locations should maintain a reasonable distance from the player.
- Spawn rates and enemy difficulty increase as the run progresses.

### Major enemy waves

Every five minutes, a massive horde of enemies spawns.

These waves contain both normal and hard enemies.

- Enemies aggressively pursue the player.
- Wave difficulty increases over time.
- Enemy composition depends on the biome.
- Waves provide periodic increases in combat intensity.

Regular enemy spawning continues independently of these major waves.

---

## 7. Weapon System

The player begins each run with their selected starting weapon.

Additional weapons can be purchased from the Traveler.

Players can manage their weapon inventory at any time.

They can:

- Equip weapons.
- Unequip weapons.
- Remove unwanted weapons.
- Replace existing weapons with new purchases.

### Automatic targeting

Weapons automatically identify and attack suitable targets without requiring manual aiming.

### Weapon XP

Weapons gain XP when enemies are killed.

Each weapon has its own progression and improves independently.

Gaining weapon levels slightly improves its statistics.

Potential upgrade attributes include:

- Damage.
- Fire rate.
- Accuracy.
- Projectile speed.
- Projectile count.
- Critical chance.
- Attack range.
- Reload speed.

Weapon progression should allow players to develop their equipment throughout a run.

---

## 8. Token Economy

Enemies drop tokens when killed.

Players collect these tokens by moving over them.

Tokens function as the primary currency during a run and are used to purchase equipment and upgrades from the Traveler.

The player must decide how to spend their available currency, balancing immediate improvements against saving for potentially better equipment.

---

## 9. The Traveler – Shop System

The Traveler is a merchant who appears at random locations throughout the world.

Players must explore to find him.

He offers equipment and consumables in exchange for tokens.

### Shop inventory

The Traveler can offer several categories of items.

**Weapons**
- New weapons.
- Alternative weapon types.
- Additional equipment.

**Weapon attachments**
- Scopes.
- Barrels.
- Magazines.
- Other weapon modifications.

**Ammunition**
- Explosive ammunition.
- Incendiary ammunition.
- Piercing ammunition.
- Other ammunition types with special effects.

**Potions**
- Instant-use effects.
- Temporary stat improvements.
- Healing.
- Other temporary abilities.

**Passive items**
- Permanent stat bonuses during the run.
- Special passive effects.
- Unique gameplay modifiers.

### Shop progression

The Traveler's available inventory improves over time based on how much money the player has spent.

Spending more money gradually unlocks access to better items.

This creates a progression system within the shop, rewarding players who actively invest in their equipment.

---

## 10. Boss System

There are four major bosses in the game.

Each boss is associated with a particular biome and has its own encounter and reward system.

### Boss encounters

Players can find and challenge bosses throughout the world.

When a boss is challenged:

1. The player is transported or moved into a dedicated boss arena.
2. The arena locks the player inside.
3. The player must defeat the boss to survive.
4. Defeating the boss unlocks the arena and allows the run to continue.

The player either defeats the boss or dies attempting the encounter.

### Boss rewards

Each boss has a unique collection of three exclusive items.

When defeated, the boss drops two of those three items.

These items can only be obtained by defeating their associated boss.

### Completing a run

Defeating all four bosses officially completes the run.

After defeating the fourth boss, the player can continue playing in endless mode.

Endless mode allows the player to continue exploring, fighting enemies and developing their build without needing to complete another objective.

---

## 11. DNA System

The DNA system is a major character progression and customisation mechanic.

Every character possesses a unique special DNA strand connected to their abilities and/or stat bonuses.

### DNA inheritance

Once a character has defeated all four bosses, their special DNA strand becomes available to copy.

Copied DNA can be combined with another character to grant that character the abilities or stat bonuses associated with the inherited strand.

### DNA slots

Each character can have a maximum of two special DNA strands:

1. **Primary DNA:** Their original, unique DNA strand.
2. **Secondary DNA:** A copied DNA strand inherited from another character.

A character retains their original DNA while gaining the additional traits of their inherited DNA.

### Example

A Scout character could inherit the Soldier's DNA.

The resulting character retains:

- The Scout's original abilities and DNA.
- The Soldier's inherited abilities and stat bonuses.

This allows players to experiment with different character combinations without allowing unlimited DNA stacking.

The DNA system should create meaningful differences between character builds and provide long-term reasons to unlock and develop multiple characters.

---

## 12. Run Progression

The game has three main layers of progression.

### During combat

- Kill enemies.
- Gain weapon XP.
- Improve weapon statistics.
- Collect tokens.
- Survive increasingly difficult enemies and waves.

### During a run

- Explore different biomes.
- Find the Traveler.
- Purchase weapons, attachments, ammunition, potions and passive items.
- Develop a stronger build.
- Locate and defeat the four bosses.

### Between runs

- Earn character XP.
- Purchase permanent character upgrades.
- Unlock and develop character abilities.
- Defeat all four bosses with different characters.
- Copy and combine character DNA strands.
- Experiment with new character builds.

---

## 13. Difficulty and Scaling

The game should progressively become more challenging as a run continues.

Difficulty can scale through:

- Increased enemy health.
- Increased enemy damage.
- Higher enemy spawn rates.
- More difficult enemy combinations.
- Stronger major waves.
- More challenging boss encounters.

The starting difficulty selected by the player determines the overall challenge of the run.

Difficulty should remain meaningful throughout the entire run, including endless mode.

---

## 14. Technical and Development Considerations

The game will be developed in Godot.

The project should use a modular, data-driven architecture wherever practical.

### Godot Resources

Custom Resources should be used to define content such as:

- Characters.
- Weapons.
- Enemies.
- Items.
- Weapon attachments.
- Ammunition types.
- Potions.
- Biomes.
- Bosses.
- DNA strands.

This allows new content to be added through resource definitions rather than requiring duplicated scripts for every new object.

### World generation

The procedural world system should support:

- Seed-based generation.
- Chunk loading and unloading.
- Deterministic biome generation.
- Procedural terrain and environmental details.
- Persistent gameplay changes where necessary.

### Performance

The game should be designed to handle:

- Large numbers of enemies.
- Continuous enemy spawning.
- Major enemy hordes.
- Multiple automatically targeting weapons.
- Procedurally generated chunks.
- Dynamic world loading and unloading.

Systems should be designed with performance and scalability in mind.

---

## 15. Development Priorities

Development should happen incrementally, prioritising a playable combat experience before implementing the more complex progression systems.

**Phase 1 – Core gameplay**
- Player movement.
- Player scene and character structure.
- Enemy scenes and health.
- Enemy chasing and obstacle navigation.
- Automatic weapon targeting.
- Weapon firing and damage.
- Enemy death and drops.

**Phase 2 – Combat progression**
- Weapon XP.
- Weapon levelling.
- Weapon stat improvements.
- Continuous enemy spawning.
- Five-minute horde waves.
- Difficulty scaling.

**Phase 3 – Procedural world**
- World seed system.
- Chunk-based generation.
- Perlin noise biome generation.
- Procedural terrain and obstacles.
- Chunk loading and unloading.
- Biome-specific enemy spawning.

**Phase 4 – Economy and equipment**
- Token drops and collection.
- Traveler spawning.
- Shop interface.
- Weapon purchasing and inventory management.
- Attachments.
- Ammunition types.
- Potions and passive items.
- Traveler inventory progression.

**Phase 5 – Characters and bosses**
- Character selection.
- Character-specific statistics.
- Unique character abilities.
- Four biome-associated bosses.
- Boss arenas and encounters.
- Exclusive boss rewards.
- Run completion and endless mode.

**Phase 6 – Permanent progression**
- Character XP.
- Permanent character upgrades.
- DNA strand definitions.
- DNA copying.
- DNA inheritance and combinations.
- Character-specific DNA progression.

**Phase 7 – Polish and expansion**
- UI improvements.
- Animations and visual effects.
- Sound effects and music.
- Balance and difficulty adjustments.
- Additional characters, weapons, enemies, items and biomes.
- Performance optimisation.

---

## 16. Overall Design Goals

The main goals of the game are:

1. **Replayability:** Procedural worlds, different characters, weapons and builds should make each run feel different.
2. **Exploration:** The infinite world and multiple biomes should encourage players to explore rather than remain in one location.
3. **Build variety:** Weapons, attachments, ammunition, items and DNA combinations should create many viable playstyles.
4. **Meaningful progression:** Players should feel rewarded both during runs and through permanent character development.
5. **Increasing challenge:** Continuous enemies, timed hordes and four powerful bosses should provide escalating challenges.
6. **Player freedom:** Players should have flexibility in how they equip weapons, develop characters and approach encounters.
7. **Long-term replayability:** The DNA system, permanent upgrades and endless mode should give players reasons to keep playing after completing individual runs.

The ultimate goal is to create a replayable 2D roguelike where exploration, combat, equipment customisation and character development all work together to create varied and rewarding runs.
