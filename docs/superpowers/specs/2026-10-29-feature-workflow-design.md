# Feature Workflow Design

## Intent

Add one concise root `AGENTS.md` so feature requests in this repository follow a repeatable loop and build a useful Obsidian knowledge base for the game.

## Goals

- Inspect relevant vault notes and Godot code before proposing a feature plan.
- Identify affected systems and explain expected connections or behavior changes.
- Ask focused questions for details that could change the implementation; settle routine choices using existing project conventions.
- Implement only after the plan and open questions are settled.
- Launch the Godot project for the user's playtest, use their report to diagnose and iterate, then document the feature after they confirm it works.
- Keep vault notes accurate, linked with Obsidian wikilinks, and useful for understanding the whole game: code purpose and behavior, system relationships, scene node hierarchies, and scene contents.

## Non-goals and constraints

- No separate vault guide, custom tooling, templates, or mandatory test framework in this change.
- No claim that a feature works until the user has playtested it successfully.
- The current game and vault are mostly empty, so instructions must establish conventions without assuming existing systems.

## Approaches

- **One root `AGENTS.md` (selected):** keep the complete workflow and vault documentation rules together, as requested and easy to maintain.
- **Root file plus vault guide:** offers room for extensive note templates but adds a second source to maintain; unnecessary for the desired concise workflow.

## Decisions

Use one root `AGENTS.md`. For feature work, inspect before asking; plan with vault and code context; implement; open the Godot project for user playtesting; iterate from feedback; and update relevant vault notes after success. Vault notes should explain relevant code and systems, record scene hierarchies and contents, and link related notes. Keep descriptions specific to actual code and scenes, and do not invent details.

## Open for implementation

Write concise, actionable instructions that apply across future feature requests and fit the existing Godot project and Obsidian vault paths.
