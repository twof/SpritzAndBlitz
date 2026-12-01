import Foundation

nonisolated enum API {
//    #if DEBUG
//    static let baseURL = URL(string: "http://localhost:8080")!
//    #else
    static let baseURL = URL(string: "https://spritzandblitz.fly.dev")!
//    #endif

    static func url(_ path: String) -> URL {
        baseURL.appending(path: path)
    }
}
