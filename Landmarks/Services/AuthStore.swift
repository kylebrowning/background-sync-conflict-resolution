//
//  AuthStore.swift
//  Landmarks
//
//  Observable auth state that views watch directly.
//  Manages authentication flow and token lifecycle.
//

import Foundation

@MainActor
@Observable
final class AuthStore {
    var isAuthenticated = false
    var isLoading = false
    var error: String?

    private var token: String?
    private let authService: AuthService

    init(authService: AuthService) {
        self.authService = authService

        // Check for existing token on init
        if let savedToken = authService.loadToken() {
            self.token = savedToken
            self.isAuthenticated = true
        }
    }

    func login(email: String, password: String) async {
        isLoading = true
        error = nil

        do {
            let token = try await authService.login(email, password)
            self.token = token
            isAuthenticated = true
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func signup(email: String, password: String) async {
        isLoading = true
        error = nil

        do {
            let token = try await authService.signup(email, password)
            self.token = token
            isAuthenticated = true
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func logout() {
        authService.clearToken()
        token = nil
        isAuthenticated = false
        error = nil
    }
}
