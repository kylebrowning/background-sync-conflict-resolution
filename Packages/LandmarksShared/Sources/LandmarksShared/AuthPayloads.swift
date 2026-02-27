import Foundation

public struct AuthInput: Codable, Hashable, Sendable {
    public let email: String
    public let password: String
    public init(email: String, password: String) {
        self.email = email
        self.password = password
    }
}

public struct TokenResponse: Codable, Hashable, Sendable {
    public let token: String
    public init(token: String) {
        self.token = token
    }
}

public struct UserApiModel: Codable, Hashable, Sendable {
    public let id: UUID
    public let email: String
    public init(id: UUID, email: String) {
        self.id = id
        self.email = email
    }
}
