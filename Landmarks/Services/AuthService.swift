//
//  AuthService.swift
//  Landmarks
//
//  Closure-based authentication service.
//  Handles login, signup, and token management.
//

import Foundation
import LandmarksShared

// MARK: - Auth Service

struct AuthService: Sendable {
    /// Log in with email and password, returns a token.
    var login: @Sendable (String, String) async throws -> String

    /// Sign up with email and password, returns a token.
    var signup: @Sendable (String, String) async throws -> String

    /// Load a previously saved token from storage.
    var loadToken: @Sendable () -> String?

    /// Clear stored token (logout).
    var clearToken: @Sendable () -> Void
}

// MARK: - Live Implementation

extension AuthService {
    private static let tokenKey = "auth_token"

    static func live(client: NetworkClient, baseURL: URL) -> AuthService {
        AuthService(
            login: { email, password in
                let input = AuthInput(email: email, password: password)
                let response = try await client.send(
                    TokenResponse.self,
                    to: baseURL.appendingPathComponent("auth/login"),
                    body: input
                )
                KeychainHelper.saveString(response.token, for: tokenKey)
                return response.token
            },
            signup: { email, password in
                let input = AuthInput(email: email, password: password)
                let response = try await client.send(
                    TokenResponse.self,
                    to: baseURL.appendingPathComponent("auth/signup"),
                    body: input
                )
                KeychainHelper.saveString(response.token, for: tokenKey)
                return response.token
            },
            loadToken: {
                KeychainHelper.loadString(for: tokenKey)
            },
            clearToken: {
                KeychainHelper.delete(for: tokenKey)
            }
        )
    }
}

// MARK: - Mock Implementation

extension AuthService {
    static var mock: AuthService {
        AuthService(
            login: { email, _ in
                try await Task.sleep(for: .milliseconds(500))
                return "mock-jwt-token-\(email)"
            },
            signup: { email, _ in
                try await Task.sleep(for: .milliseconds(500))
                return "mock-jwt-token-\(email)"
            },
            loadToken: {
                "mock-saved-token"
            },
            clearToken: { }
        )
    }
}

// MARK: - Preview Implementation

extension AuthService {
    static var preview: AuthService {
        AuthService(
            login: { _, _ in "preview-token" },
            signup: { _, _ in "preview-token" },
            loadToken: { "preview-token" },
            clearToken: { }
        )
    }
}

// MARK: - Unimplemented

extension AuthService {
    static var unimplemented: AuthService {
        AuthService(
            login: { _, _ in fatalError("login not implemented") },
            signup: { _, _ in fatalError("signup not implemented") },
            loadToken: { fatalError("loadToken not implemented") },
            clearToken: { fatalError("clearToken not implemented") }
        )
    }
}
