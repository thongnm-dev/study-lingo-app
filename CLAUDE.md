# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Behavioral guidelines

### I. Think Before Coding

> **Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### II. Simplicity First

> **Minimum code that solves the problem. Nothing speculative.**
- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### III. Surgical Changes

> **Touch only what you must. Clean up only your own mess.**
  - **Isolate Edits:** Only modify what is strictly requested to avoid breaking adjacent, working code.
  - **Match Style:** Strictly adhere to the existing code style, formatting, and design patterns without unauthorized refactoring.

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### IV. Goal-Driven Execution

> **Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

---

## Rule Level

> Whenever task code writing, modification, or review scenario, these guidelines **must** be strictly followed.
> Rules are classified by enforcement levels:

| Level | Meaning | Notes |
|-------|---------|-------|
| **`[MANDATORY]`** | Must follow | Violations may cause serious issues |
| **`[RECOMMENDED]`** | Should follow | Improves code quality and maintainability |
| **`[REFERENCE]`** | Optional | Apply based on actual situation |

## Project

A mobile app for learning **English and Japanese**. The two languages are first-class peers, not an afterthought — design every feature (vocabulary, lessons, quizzes, audio, writing practice) to work for both, and assume Japanese-specific concerns from day one: kanji/kana rendering, furigana, JLPT levels, and stroke order. The UI goal is a polished, "smooth" Material experience (Material 3, deliberate motion/transitions, no janky frames).

| Module | Path | Stack | References |
|--------|------|-------|-------|
| Mobile | `mobile/` | Flutter (iOS/Android/Web) |[`be-tech-decisions.md`](./docs/backend/architecture/tech-decisions.md)|
| Backend | `golang-services/` | Go + PostgreSQL |[`mobile-tech-decisions.md`](./docs/mobile/architecture/tech-decisions.md)|

## Documentation

Shared design docs and specs live in `docs/`:

- `docs/00_overview.md` — Project overview and high-level architecture.
- `docs/README.md` — Index of all design docs.
- `docs/mobile/<feature>/` — Per-feature screen specs (auth, overview, user, settings). Describes required states, validations, BLoCs, routes, and Vietnamese UI copy.
- `docs/backend/api.md` — API endpoint documentation.
- `docs/backend/<feature>/` — Backend design per feature (`api.md`, `design.md`, `sql.md`).
- `docs/database/schema.md` — PostgreSQL DDL schema.

Read the relevant design docs before implementing any feature.

## Localization

The app supports three locales: Vietnamese (`vi`, canonical), English (`en`), Japanese (`ja`). Vietnamese is the canonical UI language — keep copy consistent with design docs and ARB files.

## Shared conventions

- **Never** leave `TODO` / `FIXME` unresolved before finishing a task.
- **Never** hardcode secrets in source code or config files.
- Follow the API contract in `docs/backend/api.md` exactly when working on either frontend or backend.
