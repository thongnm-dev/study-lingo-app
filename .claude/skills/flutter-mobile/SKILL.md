---
name: flutter-mobile
description: |
  Develop professional mobile applications with Flutter using Clean Architecture + BLoC pattern. 
  Use this skill whenever the user needs to:
  - Generate complete project structures following Clean Architecture (presentation, domain, data layers)
  - Implement BLoC pattern for state management with best practices
  - Create repositories, use cases, entities, and models with proper dependency injection
  - Build feature-based architecture with modular, scalable design
  - Generate boilerplate code for new features (screens, BLoCs, repositories)
  - Refactor existing Flutter code to follow Clean Architecture + BLoC
  - Troubleshoot architecture or state management issues
  - Implement Equatable, Freezed, or other essential packages
  
  Trigger for any request involving Flutter architecture patterns, BLoC state management, 
  clean code principles, project structure, feature modules, or scaffolding new screens/features.
---

# Flutter Clean Architecture + BLoC Development

## Overview
> This skill enables you to scaffold, develop, and maintain Flutter applications with professional architecture. It covers the complete stack: from project initialization through feature development with Clean Architecture and BLoC pattern. Use this skill whenever you need to generate code, structure projects, or implement features following best practices in Flutter development.

## Required reading (before any draft / decision)

Before implementing any feature or making changes, read the relevant subset:

| What | When to read |
|------|-------------|
| `docs/00_overview.md` | First time working on the project |
| `docs/mobile/<feature>/` | Before implementing or modifying that feature's UI |
| `docs/backend/api.md` | When implementing data layer (remote data sources, models) |
| `docs/database/schema.md` | When understanding data shape for entities/models |
| `mobile/lib/config/di/service_locator.dart` | Before adding/modifying DI registrations |
| `mobile/lib/config/router/app_router.dart` + `route_names.dart` | Before adding/modifying routes |
| `mobile/lib/config/provider/bloc_providers.dart` | Before adding global BLoCs |
| The existing feature code under `lib/features/<feature>/` | Before modifying an existing feature |

## Checklist

Step-by-step workflow for adding a new feature page:

1. **Validate Spec** — `docs/mobile/<feature>/` for UI spec, states, validations, Vietnamese copy.
2. **Collect context**
3. **Implement code**
3.1. **Domain layer** — Create entities (Equatable), repository interface, use case(s) extending `UseCase<T, Params>`.
3.2. **Data layer** — Create model (Freezed + json_serializable, extends entity), data source (remote via `DioClient` and/or local), repository implementation that catches exceptions and returns `Either<Failure, T>`.
3.3. **Presentation layer** — Create BLoC (events + states), page, and feature-local widgets. UI calls BLoC only.
3.4. **Wire DI** — Register data source, repository, use case(s), and (if global) BLoC in `service_locator.dart`.
3.5. **Wire BLoC provider** — Global BLoCs go in `bloc_providers.dart`. Page-scoped BLoCs are provided locally via `BlocProvider` at the page.
3.6. **Wire router** — Add route constant + builder method in `route_names.dart`, add `GoRoute` in `app_router.dart`.
3.7. **Localization** — Add user-facing strings to all three ARB files (`app_vi.arb`, `app_en.arb`, `app_ja.arb`).
4. **Verify** — `flutter analyze` must be clean. Check all Pre-Finish Checklist items.

## Context (dynamic)

## Approach

> Run the phases in order. A → B are silent (no code yet); C onward produce/verify code.
> Treat the brainstorm/spec agreed in Phase A as the source of truth that Phase E checks against.

### Phase A — Resolve brainstorm (silent + confirm)

- Read the relevant `docs/mobile/<feature>/` spec plus any rows in **Required reading** that the task touches.
- Restate the goal in your own words: target screen(s), required states, validations, navigation, and Vietnamese copy.
- Surface assumptions and open questions. If multiple interpretations exist, present them — don't pick silently.
- **Confirm with the user** before writing code when the spec is ambiguous, missing, or contradicts existing code. Otherwise proceed with the stated assumptions.

### Phase B — Codebase recon (silent)

- Inspect the existing feature under `lib/features/<feature>/` and the closest analogous feature for patterns to mirror.
- Read the wiring touchpoints: `service_locator.dart`, `app_router.dart` + `route_names.dart`, `bloc_providers.dart`.
- Identify reusable assets: core widgets (`lib/core/widgets/`), `DioClient`, `UseCase` base, `Failure` types, `CurrencyFormatter`.
- Map exactly which files you will create vs. modify. Keep the change surface minimal (Surgical Changes).

### Phase C — Implementation

- Follow the **Checklist** steps 3.1 → 3.7 in dependency order: domain → data → presentation → DI → provider → router → localization.
- Domain layer is pure Dart (no Flutter imports). UseCases return `Future<Either<Failure, T>>`.
- UI talks to BLoC only — never call repositories/use cases directly.
- Add user-facing strings to all three ARB files (`app_vi.arb`, `app_en.arb`, `app_ja.arb`); Vietnamese is canonical.

### Phase D — Compile & Build

- Run `dart run build_runner build --delete-conflicting-outputs` whenever Freezed / `json_serializable` models changed.
- Run `flutter gen-l10n` (or build) after editing ARB files so generated localizations exist.
- Resolve all compile errors before moving on.

### Phase E — Đối chiếu code vs brainstorm (compliance + fix loop) ⭐

- Compare the implemented code against the Phase A brainstorm/spec, item by item: every required state, validation, copy string, and navigation path.
- For each gap or deviation, fix it and re-run Phase D. **Loop** until code fully matches the agreed spec.
- If a deviation is intentional (spec was wrong or impractical), note it for Phase G instead of silently diverging.

### Phase F — Verify and Self review

- `flutter analyze` must be clean.
- Walk the **Pre-Finish Checklist** and confirm every box.
- Self-review against **Conventions & Prohibitions**: dependency direction `presentation → domain → data`, no `print`, no `TODO`/`FIXME`, no manual edits to generated files.

### Phase G — Report & Raise QA Clarification

- Summarize what changed: files created/modified, new routes, new DI registrations, new strings.
- List anything skipped, deferred, or deviating from the spec (from Phase E) with the reason.
- Raise QA clarification questions for any spec ambiguity discovered during implementation that the user still needs to decide.

## Commands

## Conventions & Prohibitions

### Do
- Equatable on entities; Freezed + `json_serializable` for models (codegen via `build_runner`).
- UseCases return `Future<Either<Failure, T>>` (dartz). Catch exceptions in the repository and convert to `Failure`.
- Vietnamese is the canonical user-facing language; keep copy consistent with the design docs under `docs/mobile/<feature>/` and ARB files under `lib/l10n/`.
- Use `AppRoutes` builder methods (e.g., `AppRoutes.groupDetail(groupId)`) for navigation; never hand-build path strings.
- Prefer core widgets (`lib/core/widgets/`) over re-implementing common UI per feature.
- Monetary amounts use `int` (minor units / đồng) in entities and `CurrencyFormatter` for display.

### Do NOT
- **DO NOT** use `print` for debug output — use a logging package if needed.
- **DO NOT** leave unresolved `TODO` or `FIXME` comments.
- **DO NOT** mix BLoC and Riverpod in the same implementation.
- **DO NOT** call repositories or use cases directly from the UI — always go through BLoC.
- **DO NOT** create global state — use `GetIt` as a service locator instead of `Provider`.
- **DO NOT** manually edit generated files (`*.freezed.dart`, `*.g.dart`) — run `build_runner` instead.
- **DO NOT** import Flutter packages in the domain layer — use pure Dart only.

## Pre-Finish Checklist

- [ ] `flutter analyze` is clean.
- [ ] All new screens have a registered route in `config/router/app_router.dart` with a constant (and builder method for parameterized routes) in `lib/config/router/route_names.dart`.

- [ ] Global BLoCs are registered in `config/provider/bloc_providers.dart`; page-scoped BLoCs are provided locally.
- [ ] All new data sources, repositories, use cases are registered in `config/di/service_locator.dart`.
- [ ] Domain layer is pure Dart — no Flutter imports in `domain/`.
- [ ] Dependency direction: `presentation → domain → data`. No reverse imports.
- [ ] Freezed/json_serializable models have up-to-date generated files (`dart run build_runner build --delete-conflicting-outputs`).
- [ ] No `print()` statements, no unresolved `TODO`/`FIXME`.
- [ ] `pubspec.yaml` includes any newly required dependencies.
- [ ] New user-facing strings are added to all three ARB files (`app_vi.arb`, `app_en.arb`, `app_ja.arb`).

## References