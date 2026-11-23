# Architecture

SwiftUI throughout. No `UIViewController`, no coordinator, no factory.

## Layers

```
View  ──────▶  ViewModel  ──────▶  Repository  ──▶  DataSource  ──▶  RealHTTP
(SwiftUI)      (@Observable)       (protocol)       (concrete)        (network)
```

| Layer | Knows about | Does not know about |
|---|---|---|
| View | its view model, the environment | the network, other screens' internals |
| ViewModel | a repository *protocol*, its own state | SwiftUI, views, navigation |
| Repository | a data source | view models, SwiftUI |
| DataSource | `HTTPClient` and request types | anything above it |

The rule that matters: **view models hold no SwiftUI types.** `LoginVM` is a
plain class with strings on it. That is what makes the interesting half of a
screen testable without a screen.

## Navigation

`RootView` owns the app's single `NavigationStack` and decides login vs tab bar.
Every push happens inside that one stack.

Navigation lives where the tap is. A row is a `NavigationLink(value:)` carrying
a model value; a `.navigationDestination(for:)` beside the list turns that
value into a screen. `HomeView` holds the endpoint-to-screen mapping that a
coordinator used to own, right next to the list that triggers it.

Models used as routes conform to `Hashable` for this reason.

> **Do not use `NavigationLink(destination:)`.** A view pushed that way never
> registers its own `navigationDestination`s, so every link inside it silently
> becomes a dead tap. Push values, not views.

## Dependency injection

`Services` is a struct of repository protocols, reached through the
environment:

```swift
@Environment(\.services) private var services
```

`Services.live` builds the real graph with one shared `HTTPClient`. Tests build
their own with fakes.

**Repositories are passed into `load(using:)`, not stored on the view model.**
That sidesteps needing the environment at `init` time — a `@State` view model
is created before the environment exists — and makes tests one-liners:

```swift
await sut.load(using: MockUsersRepository())
```

## State and concurrency

View models are `@Observable` classes held as `@State` by the view that owns
them. Loading is a plain `async` method the view calls from `.task`.

`.task` re-runs when a view reappears, so loads guard against refetching:

```swift
guard users.isEmpty, errorMessage == nil else { return }
```

The target builds with `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, so every
type is `@MainActor` unless marked otherwise.

> **Sharp edge:** a `@MainActor` class that *stores* an `async` closure gets an
> isolated `deinit`, and releasing it aborts in the Swift runtime.
> `EndpointDetailsView` is a struct — structs have no `deinit` — so it holds
> the `DetailsSource` and passes it to the view model only as an argument.
> Found by the unit tests, not by using the app.

## Presentation models

The details screen does not know about `User` or `Post`. Each converts itself
into a `Details` value (icon, title, subtitle, sections of rows) and the screen
renders only that. Adding an entity is a mapping in
`Details+Mapping.swift`, not a new screen.

Spoken and magnified wording lives in `Details+Accessibility.swift`, on the
model rather than in the view, so it can be unit tested.

## Adaptive layout

`TabbarView` chooses between a bottom bar and a trailing rail on the screen's
**proportions**, not the device model:

```swift
width / height >= 0.6   // rail
```

The size class cannot make this call: an unfolded iPhone Duo reports `.compact`
exactly like any other phone, and at 466pt it is only 26pt wider than an
iPhone 17 Pro Max. Its 0.69 ratio against a phone's ~0.46 separates them
cleanly, and the rule keeps working folded, in landscape, and on iPad.

`AnyLayout` swaps the stack without rebuilding the children, so the selected
tab survives a fold or rotation.

Everything that exists only for that mode is marked `// iPhone Duo`.

## File layout

```
Basic/
├── App/              BasicApp, RootView — the one NavigationStack
├── Extensions/       small, generic helpers only
├── Features/
│   └── <Feature>/    <Feature>View.swift, <Feature>VM.swift, + its own helpers
└── Services/
    ├── Models/       Codable + Hashable value types
    ├── Requests/     one APIResourceConvertible per call
    ├── Datasources/  turn requests into results
    ├── Repositories/ protocol + concrete implementation
    └── Services/     the container and its environment key
```

A helper used by exactly one feature lives in that feature's folder
(`NotchedBarShape`, `SkeletonView`). It moves to `Extensions/` only when a
second feature needs it.
