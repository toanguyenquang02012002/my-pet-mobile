import Foundation

enum StreamEnvironmentName: String {
    case dev
    case prod
}

struct StreamEnvironment {
    let name: StreamEnvironmentName
    let serverBaseURL: URL
    let roomId: String
    let clientId: String

    var subscriberWebSocketURL: URL {
        var components = URLComponents(url: serverBaseURL, resolvingAgainstBaseURL: false)!
        components.scheme = components.scheme == "https" ? "wss" : "ws"
        components.path = "/ws/stream/\(roomId)"
        components.queryItems = [
            URLQueryItem(name: "role", value: "subscriber"),
            URLQueryItem(name: "clientId", value: clientId)
        ]
        return components.url!
    }

    var chatWebSocketURL: URL {
        var components = URLComponents(url: serverBaseURL, resolvingAgainstBaseURL: false)!
        components.scheme = components.scheme == "https" ? "wss" : "ws"
        components.path = "/ws/chat/\(roomId)"
        components.queryItems = [
            URLQueryItem(name: "role", value: "mobile"),
            URLQueryItem(name: "clientId", value: clientId)
        ]
        return components.url!
    }

    static var current: StreamEnvironment {
        let defaults = UserDefaults.standard
        let envName = defaults.string(forKey: Keys.environmentName)
            .flatMap(StreamEnvironmentName.init(rawValue:))
            ?? defaultEnvironmentName
        let baseURLString = defaults.string(forKey: Keys.serverURL)
            ?? defaultServerURLString(for: envName)
        let roomId = defaults.string(forKey: Keys.roomId) ?? "dev"
        let clientId = defaults.string(forKey: Keys.clientId) ?? "iphone"

        return StreamEnvironment(
            name: envName,
            serverBaseURL: URL(string: baseURLString) ?? URL(string: defaultServerURLString(for: .dev))!,
            roomId: roomId,
            clientId: clientId
        )
    }

    static func save(serverURL: String, roomId: String) {
        UserDefaults.standard.set(serverURL, forKey: Keys.serverURL)
        UserDefaults.standard.set(roomId, forKey: Keys.roomId)
    }

    private static var defaultEnvironmentName: StreamEnvironmentName {
        #if DEBUG
        return .dev
        #else
        return .prod
        #endif
    }

    private static func defaultServerURLString(for environment: StreamEnvironmentName) -> String {
        switch environment {
        case .dev:
            #if targetEnvironment(simulator)
            return "http://localhost:8080"
            #else
            return "http://192.168.1.10:8080"
            #endif
        case .prod:
            return "https://my-pet-server.example.com"
        }
    }

    enum Keys {
        static let environmentName = "MYPET_STREAM_ENV"
        static let serverURL = "MYPET_STREAM_SERVER_URL"
        static let roomId = "MYPET_STREAM_ROOM_ID"
        static let clientId = "MYPET_STREAM_CLIENT_ID"
    }
}
