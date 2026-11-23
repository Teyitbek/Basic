# Adding a feature

A worked recipe, using "add a Comments screen reached from a post" as the
example. Adapt the parts you need; skip the ones you don't.

Read [CODE_STYLE.md](CODE_STYLE.md) first if you have not, and
[ARCHITECTURE.md](ARCHITECTURE.md) for why the layers are shaped this way.

## 1. The model

`Basic/Services/Models/Comment.swift`:

```swift
struct Comment: Codable, Hashable {
    let id: Int
    let postId: Int
    let name: String
    let email: String
    let body: String
}
```

`Hashable` only matters if it will be a navigation value — but it is free here
and costs nothing.

## 2. The request

`Basic/Services/Requests/GetCommentsRequest.swift`:

```swift
struct GetCommentsRequest: Codable, APIResourceConvertible {
    typealias Result = [Comment]
    let postId: Int

    func request() -> HTTPRequest {
        HTTPRequest {
            $0.path = Endpoint.baseURL + "/posts/\(postId)/comments"
            $0.method = .get
            $0.maxRetries = 3
        }
    }
}
```

## 3. The data source and repository

Add the method to `PostsDataSource`:

```swift
func getComments(postId: Int) async throws -> [Comment] {
    try await client.fetch(GetCommentsRequest(postId: postId))
}
```

Then to **both** the protocol and the class in `PostsRepository.swift`. The
protocol is the part everything else depends on — forgetting it is the usual
mistake.

## 4. The mock

`BasicTests/Helpers/MockRepositories.swift`, so tests can fake it:

```swift
var getCommentsResult: Result<[Comment], Error> = .success([])

func getComments(postId: Int) async throws -> [Comment] {
    try getCommentsResult.get()
}
```

Add a builder to `Fixtures.swift` too if the model has more than two or three
fields.

## 5. The view model

`Basic/Features/Comments/CommentsVM.swift`:

```swift
@Observable
final class CommentsVM {
    private(set) var comments: [Comment] = []
    private(set) var errorMessage: String?
    private(set) var isLoading = false

    func load(postId: Int, using repository: PostsRepositoryProtocol) async {
        guard comments.isEmpty, errorMessage == nil else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            comments = try await repository.getComments(postId: postId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

The guard matters: `.task` runs again whenever the view reappears.

## 6. The tests

Before the view, while the behaviour is still clear. `BasicTests/CommentsVMTests.swift`:

```swift
func test_load_onSuccess_storesTheComments() async {
    repository.getCommentsResult = .success([Fixtures.comment()])

    await sut.load(postId: 1, using: repository)

    XCTAssertEqual(sut.comments.count, 1)
}

func test_load_onFailure_reportsAnError() async { ... }
func test_load_whenCalledAgain_doesNotRefetch() async { ... }
```

Async tests need no expectations — mark the test `async` and `await` the call.

## 7. The view

`Basic/Features/Comments/CommentsView.swift`:

```swift
struct CommentsView: View {
    let postId: Int

    @Environment(\.services) private var services
    @State private var viewModel = CommentsVM()

    var body: some View {
        List(viewModel.comments, id: \.self) { comment in
            ...
        }
        .navigationTitle("Comments")
        .overlay { if viewModel.isLoading { ProgressView().controlSize(.large) } }
        .task { await viewModel.load(postId: postId, using: services.postsRepo) }
    }
}
```

Add a `#Preview`.

## 8. Wire the navigation

In whichever view the user taps from — `PostsView` here:

```swift
NavigationLink(value: post) { ... }
.navigationDestination(for: Post.self) { post in
    CommentsView(postId: post.id)
}
```

**Push a value, never a view.** `NavigationLink(destination:)` breaks every
`navigationDestination` inside the view it pushes.

## 9. Strings

Build once and Xcode's extraction adds any new literals to
`Localizable.xcstrings`. Fill in the Russian column; untranslated keys fall
back to English.

## 10. Check it

- `Cmd + U` — tests green.
- Run it, and look at the screen on a normal phone **and** on an iPhone Duo if
  the feature has any layout of its own.
- If it is a new reusable shape, helper or state, add a line to
  [README.md](README.md); if it leaves something unfinished, add a line to
  [gaps.md](gaps.md).

## Where files go

A helper used by one feature lives in that feature's folder. It moves to
`Extensions/` only when a second feature needs it — `NotchedBarShape` and
`SkeletonView` stay put for that reason, while `View+Shimmer` is generic.
