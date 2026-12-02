import Foundation

/// Which backend the build talks to.
///
/// The `Basic` scheme builds the default (`Debug`/`Release`) configurations and
/// runs against **prod**. The `Basic-Dev` scheme builds the `Debug-Dev`/
/// `Release-Dev` configurations, which define the `DEV` compiler flag, and runs
/// against **dev**. Nothing in the code picks the environment — the scheme does.
enum AppEnvironment {
    case prod
    case dev

    static let current: AppEnvironment = {
        #if DEV
        return .dev
        #else
        return .prod
        #endif
    }()

    /// Short name, handy for debug overlays or logging.
    var name: String {
        switch self {
        case .prod: return "prod"
        case .dev:  return "dev"
        }
    }

    var baseURL: String {
        switch self {
        case .prod: return "https://jsonplaceholder.typicode.com"
        // TODO: point this at your real dev backend. It currently mirrors prod
        // so dev builds work out of the box.
        case .dev:  return "https://jsonplaceholder.typicode.com"
        }
    }
}

enum EndpointKind: Hashable {
    case users
    case posts
    case post(id: Int)
    case createPost
}

/// `Hashable` because `NavigationLink(value:)` uses the value itself as the
/// route — there is no coordinator deciding what a tap means any more.
struct Endpoint: Hashable {
    static var baseURL: String { AppEnvironment.current.baseURL }

    let method: String
    let path: String
    let kind: EndpointKind

    var url: String {
        Self.baseURL + path
    }

    var title: String {
        "\(method) \(path)"
    }

    /// Method padded to a fixed width so paths line up in a monospaced list.
    var listTitle: String {
        "\(method.padding(toLength: 7, withPad: " ", startingAt: 0))\(path)"
    }
}
