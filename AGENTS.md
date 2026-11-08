# Project workflow

This repository contains the Godot project in `creating-a-game/` and the Obsidian vault in `Knowledge of everything Game/`. For feature work, use this workflow:

1. **Understand the current project.** Check the working tree, search the vault for the feature and related systems, then inspect the relevant Godot project settings, scenes, scripts, and resources. Treat running code and scenes as evidence of current behavior; check and correct vault notes when they disagree. Identify the systems and files the change may affect.
2. **Plan and clarify.** Summarize the feature, the relevant existing systems, the intended changes, and likely effects on their connections. Ask focused questions when an unanswered detail could change the design or implementation. Once those are resolved, proceed with a concise plan and state any small assumptions; do not add an approval step when the request is already clear.
3. **Implement.** Follow existing project patterns. Keep changes focused and update any affected scenes, scripts, resources, and connections together.
4. **Open a playtest.** Launch the Godot project and run the relevant game scene so the user can test it. Leave the game available for them and describe what to try. Do not report the feature as working or document it as complete until the user confirms the playtest succeeded.
5. **Iterate on feedback.** If the user reports a problem, use their observations and available Godot output to reproduce or diagnose it. Reassess the plan and affected systems, make a focused fix, then launch the playtest again. Repeat until the user confirms it works.
6. **Update the knowledge vault.** After confirmation, create or update the relevant notes in `Knowledge of everything Game/`. Record the implemented behavior and its connections based on the actual code and scenes. Link related notes and include the code or scene locations so the documentation stays useful as the game grows.

## Skill handoffs

- **Before feature changes — `brainstorming`:** After inspecting the relevant code and vault notes, use this skill to clarify the requested behavior, affected systems, and consequential unknowns. Keep the plan proportionate to the feature. Ask only questions whose answers could change the work; when the request is clear, proceed without an extra approval pause.
- **When a bug or unexpected behavior appears — `systematic-debugging`:** Use this before proposing a fix. Investigate the user's report and available errors, reproduce the issue when practical, compare related working code, and test one root-cause hypothesis at a time. Use the smallest useful failing check; for gameplay behavior this may be the exact Godot playtest steps. Add an automated test when it fits, but do not introduce a test framework just for this workflow. After a fix, reopen the same playtest and hand it back to the user.
- **After successful user playtesting — `obsidian-markdown`:** Use this while creating or editing vault notes. Follow Obsidian Markdown conventions for properties and wikilinks, and document actual code purpose and connections, repo-relative file paths, scene hierarchies, and scene contents as described below.

## Handoffs and waiting

When a clarification or approval is needed, stop repository work and wait for the user's response. After launching the playtest, hand it to the user and stop running commands; wait for their result. Resume only to implement or fix the feature based on their feedback, or, after they confirm success, to edit the knowledge vault. Do not continue unrelated work while waiting.

## Searching and linking the vault

- Find notes with `rg --files "Knowledge of everything Game" -g "*.md" -g "!.obsidian/**"`; search their contents with `rg -n -i "<feature or system terms>" "Knowledge of everything Game" -g "*.md" -g "!.obsidian/**"`. Search alternate names, script or scene basenames, and related system terms when needed. Read the matching notes and follow their wikilinks to understand connections before changing a system.
- Use Obsidian wikilinks for notes within the vault: `[[Note Title]]`, with `[[Note Title#Heading]]` for a relevant section. Use the exact note title, verify the target exists when practical, and update links if a note is renamed. Link notes about related features, systems, scripts, and scenes rather than copying whole explanations between notes.
- In vault notes, write code and scene locations as paths relative to the repository root in inline code, for example `creating-a-game/scripts/player.gd` or `creating-a-game/scenes/level.tscn`. These files are outside the vault, so do not present those paths as vault wikilinks.
- Follow existing note conventions. If the vault has no convention yet, use a clear title, concise YAML properties (`title`, relevant `tags`), descriptive headings, and wikilinks to related notes. Keep statements specific to the implementation; mark unresolved or inferred details instead of presenting guesses as fact.

## What the knowledge base should capture

Build toward coverage of the whole game over time. Add detail when a feature introduces or changes a code file, scene, or system; avoid making a separate note for every file when a related system note is clearer.

- **Code and systems:** For relevant scripts and code, record the repository-relative path, purpose, how it works (key logic, state, inputs, and outputs), what uses or calls it, what it depends on, and how it connects to other systems. Explain important mechanics and the flow between systems, not just class or function names.
- **Scenes:** For each relevant scene, record its repository-relative path and actual node hierarchy. Explain the roles of important nodes and their attached scripts, resources, signals, and notable configuration; describe how the scene is used and how it connects to other scenes or systems. Update this when the hierarchy or contents change.
- **Accuracy and maintenance:** Inspect current files before documenting. Keep notes synchronized with implementation, add wikilinks between related concepts, and prefer updating an existing explanation over maintaining conflicting duplicates. Never invent scene contents, code behavior, or system relationships.
