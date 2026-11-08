# Feature Workflow AGENTS.md Implementation Plan

> **For agentic workers:** Implement this plan task-by-task in the current session. Steps use checkbox syntax for tracking.

**Goal:** Add one concise root `AGENTS.md` that guides feature implementation and builds a complete, linked Obsidian knowledge base for the game.

**Architecture:** Keep all persistent workflow guidance in the repository root `AGENTS.md`. The instructions cover discovery, clarification, impact planning, implementation, Godot playtesting and iteration, then post-success vault documentation.

**Tech Stack:** Markdown; Godot project; Obsidian vault.
**Spec:** `docs/superpowers/specs/2026-10-29-feature-workflow-design.md`

## Global Constraints

- Use one root `AGENTS.md`; do not add a separate vault guide or tooling.
- Read relevant current code and vault notes before planning a feature.
- Do not claim success or update feature knowledge as complete until the user confirms playtesting succeeded.
- Document only observed code, scene, and system details; do not invent missing details.

## Review Focus

- Feature does not launch or fails in Godot: keep the feature in the playtest/diagnosis loop and do not mark it complete.
- Vault note describes stale or inferred behavior: verify against current code and scenes, and label unresolved details.
- Scene hierarchy or system connections are omitted: document the observed hierarchy, contents, and links to related systems.

---

### Task 1: Write the project workflow instructions

**Files:**
- Create: `AGENTS.md`

**Interfaces:**
- Consumes: approved design in `docs/superpowers/specs/2026-10-29-feature-workflow-design.md`.
- Produces: concise repository-wide instructions for future feature requests.

- [x] **Step 1: Add the feature workflow**

  In `AGENTS.md`, specify this sequence: inspect relevant vault notes and Godot code; explain affected systems and likely connections; ask only consequential clarifying questions; present a plan and resolve open questions before implementation; implement using existing project patterns; launch the Godot project for user playtesting; diagnose and iterate from user feedback if needed; after the user confirms success, update the relevant vault notes.

- [x] **Step 2: Add vault documentation expectations**

  Require notes to cover the whole game over time. For code, record its relative repository path, purpose, how it works, what uses it, and connections to other systems. For scenes, record the relative scene path, node hierarchy, important node contents/roles, and system connections. Use Obsidian properties and wikilinks consistently with the existing vault; where no convention exists, use clear titles and accurate links. Update or link related notes instead of duplicating facts, and mark unknowns rather than guessing.

- [x] **Step 3: Review the file against the design**

  Read `AGENTS.md` and confirm it is concise, preserves the approved playtest gate and iteration loop, includes code and scene knowledge-base requirements, and adds no separate guide, tooling, or mandatory test framework.

## Self-review

- The workflow requirements in the approved design map to Task 1, Step 1.
- Code purpose, operation, usage, and system connections map to Task 1, Step 2.
- Scene hierarchy and contents map to Task 1, Step 2.
- No test framework or application code change is needed for this instructions-only file; verification is a direct content review.
- The plan is intentionally limited to the single approved root file.
