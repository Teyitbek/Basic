# Code style

Conventions this codebase already follows. Match the surrounding code; where
this file and the code disagree, the code wins and this file needs fixing.

## Comments

**Write why, not what.** The code says what it does. A comment earns its place
when it records a decision, a constraint, or something that cost time to find.

```swift
// Good — records a constraint that is invisible in the code
// `.task` re-runs on reappearance; don't refetch what we have.
guard details == nil, errorMessage == nil else { return }

// Bad — restates the line below it
// Set isLoading to true
isLoading = true
```

Numbers that came from somewhere get their reasoning written down. If a
constant could be any value, say why it is this one.

Doc comments (`///`) go on types and on anything a caller could misuse. Plain
`//` for reasoning inside a body.

## Naming

- Views: `<Feature>View`. View models: `<Feature>VM`.
- Booleans read as assertions: `isLoading`, `isShowingError`, `usesSideRail`.
- Loading methods are `load(...)`, not `fetchData` or `getStuff`.
- No abbreviations beyond the established `VM`.

## Views

Keep `body` readable. Pull anything with its own logic into a private computed
property or method below it, in the order it appears on screen:

```swift
var body: some View { ... }

private var header: some View { ... }
private func row(_ row: DetailsRow) -> some View { ... }
```

Group related modifiers and put a comment above a modifier whose purpose is not
obvious (accessibility grouping, hit testing, layout tricks).

Views take the data they need plus closures for what they cannot decide
themselves:

```swift
struct LoginView: View {
    let onLoginSuccess: () -> Void
}
```

Every view gets a `#Preview`. Where a view has distinct states, give each one a
named preview (`#Preview("Loading")`).

## View models

```swift
@Observable
final class ThingVM {
    private(set) var things: [Thing] = []
    private(set) var errorMessage: String?
    private(set) var isLoading = false

    func load(using repository: ThingRepositoryProtocol) async { ... }
}
```

- `final class`, `@Observable`.
- State is `private(set)` unless the view binds to it. Fields the user types
  into are `var` so the view can bind (`$viewModel.name`).
- No SwiftUI imports.
- Dependencies arrive as parameters, not stored properties.
- Use `defer { isLoading = false }` so the flag is cleared on every path.

## Services

One request type per call, conforming to `APIResourceConvertible`:

```swift
struct GetPostRequest: Codable, APIResourceConvertible {
    typealias Result = Post
    let id: Int

    func request() -> HTTPRequest { ... }
}
```

Every repository has a protocol next to it in the same file. The protocol is
what everything else depends on; the concrete type is only built in
`Services.live` and in tests.

Models are `struct`s, `Codable`, and `Hashable` when used as navigation values.

## Platform-specific code

Code that exists only for one device mode is marked inline so the standard path
can be read on its own:

```swift
case .vertical: AnyLayout(VStackLayout(spacing: 0)) // iPhone Duo
```

## Tests

`test_<what you do>_<what should happen>`, so the failure line reads as a
sentence. Given / When / Then marked with comments where it helps. `sut` for
the object under test. See [TESTING.md](TESTING.md) for the rest.

## Strings

User-facing text goes through the string catalog (it is picked up
automatically). Accessibility labels count as user-facing.

## Formatting

Four spaces, no tabs. Trailing closure syntax where it reads better. Let the
line break where SwiftUI modifiers chain — one modifier per line once there is
more than one.
