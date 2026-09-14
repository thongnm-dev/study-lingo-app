---
paths: ["**/*.dart"]
---

# Flutter / Dart Conventions (Basic)

Universal Flutter best practices. Applies to every `.dart` file in the `mobile/` module.
References: [Effective Dart](https://dart.dev/effective-dart), [Flutter style guide](https://docs.flutter.dev/development/ui/layout).

## Formatting & Tooling

- Format all code with `dart format`. Never hand-format.
- `flutter analyze` must be clean before finishing a task; fix all lints, don't suppress.
- Run code generation (`build_runner`) after changing Freezed / json_serializable / BLoC files.
- Group imports: `dart:`, `package:` (third-party), then relative project imports — separated by blank lines.

## Naming

- Files: `snake_case.dart` (`user_repository.dart`, `login_bloc.dart`).
- Classes, enums, typedefs, extensions: `PascalCase`. Members, variables: `camelCase`.
- Constants: `camelCase` (`defaultTimeout`), not `SCREAMING_CAPS`.
- Private identifiers start with `_`. Don't expose what callers don't need.
- Suffix by role: `LoginBloc`, `LoginState`, `LoginEvent`, `UserModel`, `UserEntity`, `AuthRepository`.

## Widgets

- Prefer `const` constructors wherever possible to avoid needless rebuilds.
- Prefer composition over deep widget nesting; extract reusable widgets into their own classes, not helper methods returning `Widget`.
- Keep `build()` pure — no side effects, no async work, no business logic.
- Always provide `Key`s for items in dynamic lists.
- Dispose controllers, focus nodes, and stream subscriptions in `dispose()`.

## State Management (BLoC)

- One BLoC per feature; keep UI dumb — widgets render state and dispatch events only.
- Events and states are immutable (use Freezed / Equatable); never mutate state in place.
- Emit new states; never call `emit` after a BLoC is closed (guard async gaps).
- Provide BLoCs via `BlocProvider`; dispose is handled by the provider, don't close manually unless you created it.
- Use `BlocBuilder` for rebuilds, `BlocListener` for side effects (navigation, snackbars), `BlocSelector` to narrow rebuilds.

## Architecture (Clean Architecture)

- Respect layer boundaries: `presentation` → `domain` → `data`. Domain depends on nothing.
- Entities live in `domain`; models (with serialization) live in `data` and map to entities.
- Business logic goes in use cases / repositories, never in widgets or BLoCs.
- Depend on abstractions (repository interfaces in `domain`, implementations in `data`).

## Async & Error Handling

- Always `await` futures or handle them explicitly; never leave dangling futures.
- Handle errors at boundaries; surface failures as typed results/states, don't swallow exceptions.
- Check `mounted` before using `BuildContext` after an `await` in widgets.
- Don't block the UI thread; offload heavy work with `compute`/isolates.

## Localization

- Never hardcode user-facing strings — use ARB localization (`vi` canonical, plus `en`, `ja`).
- Keep all three locales in sync when adding or changing copy.

## Comments & Docs

- Document public APIs with `///` doc comments. Comment the *why*, not the *what*.
- No leftover `TODO`/`FIXME` when finishing a task.

## Testing

- Test names describe behavior: `should emit [Loading, Success] when login succeeds`.
- Use `bloc_test` for BLoCs; `flutter_test` + `mocktail`/`mockito` for units and widgets.
- Tests must not depend on execution order or real network/clock.

## Security

- Never hardcode secrets or API keys — load from environment / secure config.
- Store tokens in secure storage, not `SharedPreferences` plaintext.
- Validate input at boundaries before sending to the backend.