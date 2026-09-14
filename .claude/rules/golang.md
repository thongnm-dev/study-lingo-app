---
paths: ["**/*.go"]
---

# Go Conventions (Basic)

Universal Go best practices. Applies to every `.go` file in any project using this framework.
References: [Effective Go](https://go.dev/doc/effective_go), [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments).

## Formatting & Tooling

- Format all code with `gofmt` / `goimports`. Never hand-format.
- `go vet ./...` and the linter must be clean before finishing a task.
- Group imports in three blocks: stdlib, third-party, internal — separated by blank lines.

## Naming

- Packages: short, lowercase, singular, no underscores or camelCase (`user`, not `users`/`userPkg`).
- Exported = `PascalCase`, unexported = `camelCase`. No `snake_case` identifiers.
- Initialisms keep consistent case: `userID`, `HTTPServer`, `apiURL` — not `userId`, `HttpServer`.
- Interfaces describe behavior (`Reader`, `Service`), never `IService` / `ServiceInterface`.
- Constructors: `New{Type}`. Error vars: `Err{Name}`.
- Don't stutter: in package `user`, use `user.Service`, not `user.UserService`.
- Keep receiver names short and consistent per type (`s *server`); never `this`/`self`.

## Error Handling

- Always handle errors. Don't discard with `_` unless intentional and commented.
- Wrap with context using `%w`: `fmt.Errorf("load user %s: %w", id, err)`.
- Compare with `errors.Is` / `errors.As`, never `==` on wrapped errors or by string match.
- Return errors, don't `panic` for normal control flow.
- Error strings: lowercase, no trailing punctuation (`"user not found"`).

## Context

- `context.Context` is the first parameter of any function that does I/O or can block.
- Never store a `context.Context` in a struct field — pass it explicitly.
- Propagate the incoming context; don't create a fresh `context.Background()` mid-call-chain.

## Structs & Control Flow

- Use field names in struct literals (`User{Name: n}`), not positional values.
- Return early to reduce nesting; keep the happy path at the leftmost indentation.
- Accept interfaces, return concrete types. Keep interfaces small and defined at the consumer.

## Concurrency

- Every goroutine must have a clear exit (context cancel, closed channel, `WaitGroup`).
- Guard shared mutable state; run concurrent code/tests with `-race`.
- Avoid global mutable state — inject dependencies via constructors.

## Comments & Docs

- Every exported type, func, and package has a doc comment starting with its name.
- Comment the *why*, not the *what*. No leftover `TODO`/`FIXME` when finishing a task.

## Testing

- Test names: `Test{Type}{Method}_{Scenario}`.
- Prefer table-driven tests with `t.Run` subtests; run with `-race`.
- Tests must not depend on execution order or wall-clock `sleep`.

## Security

- Never hardcode secrets — load from environment / config.
- Validate input at boundaries; use parameterized queries (no string-built SQL).