# API contract

Everything the app talks to. The server is
[jsonplaceholder](https://jsonplaceholder.typicode.com), a public fake API — it
accepts writes and echoes them back without storing anything.

**Base URL:** `https://jsonplaceholder.typicode.com`, defined once as
`Endpoint.baseURL`.

## Endpoints in use

| Method | Path | Returns | Used by |
|---|---|---|---|
| `GET` | `/users` | `[User]` | Users list |
| `GET` | `/posts` | `[Post]` | Posts list |
| `GET` | `/posts/{id}` | `Post` | `GET /posts/1` row |
| `POST` | `/posts` | `Post` (echo, `id` 101) | `POST /posts` row |

`GET` requests set `maxRetries = 3`. `POST` does not.

## Payloads

### User

```json
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": { "lat": "-37.3159", "lng": "81.1496" }
  },
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
```

`User` also carries `avatar: String?`, defaulting to `"person.fill"`. It is an
SF Symbol name for the details header, **not** part of the server payload — it
survives decoding because it has a default value.

### Post

```json
{ "id": 1, "userId": 1, "title": "sunt aut facere...", "body": "quia et..." }
```

### NewPost (request body for `POST /posts`)

```json
{ "title": "New Post", "body": "Created from the Basic app", "userId": 1 }
```

Sent as `NewPost.sample`; the app has no compose screen.

## Decoding

One shared decoder with `.convertFromSnakeCase`:

```swift
response.decode(T.Result.self, decoder: .snakeCaseDecoder())
```

`userId` survives this: the strategy only rewrites keys containing
underscores, and leaves already-camelCase keys alone.

## How a call is made

```swift
// 1. A request type describes the call
struct GetPostRequest: Codable, APIResourceConvertible {
    typealias Result = Post
    let id: Int

    func request() -> HTTPRequest {
        HTTPRequest {
            $0.path = Endpoint.baseURL + "/posts/\(id)"
            $0.method = .get
            $0.maxRetries = 3
        }
    }
}

// 2. A data source turns it into a result
func getPost(id: Int) async throws -> Post {
    try await client.fetch(GetPostRequest(id: id))
}

// 3. A repository exposes it behind a protocol
```

`HTTPClient.fetch(_:)` in `RealHTTP+Extensions.swift` is the only place
requests and decoding meet. The `Result` associated type is what makes the
call site type-safe without a cast.

## Errors

There is no typed error domain. Anything thrown — transport, decoding — reaches
the view model's `catch` and is surfaced as `error.localizedDescription`.

Tests assert that *some* message arrived, never its wording: the text comes
from the system and changes between iOS versions.

## Adding an endpoint

1. A model in `Services/Models/` if the shape is new.
2. A request in `Services/Requests/`.
3. A method on the data source.
4. The same method on the repository **and its protocol**.
5. A case in `MockRepositories.swift` so tests can fake it.
