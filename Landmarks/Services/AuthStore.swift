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

    private let authService: AuthService

    init(authService: AuthService) {
        self.authService = authService

        isAuthenticated = authService.loadToken() != nil
    }

    func login(email: String, password: String) async {
        isLoading = true
        error = nil

        do {
            _ = try await authService.login(email, password)
            isAuthenticated = true
        } catch NetworkError.clientError(401) {
            self.error = "Invalid email or password."
        } catch {
            self.error = "Couldn't sign in. Try again."
        }

        isLoading = false
    }

    func signup(email: String, password: String) async {
        isLoading = true
        error = nil

        do {
            _ = try await authService.signup(email, password)
            isAuthenticated = true
        } catch NetworkError.clientError(409) {
            self.error = "That email already has an account. Sign in instead."
        } catch {
            self.error = "Couldn't create your account. Try again."
        }

        isLoading = false
    }

    func logout() {
        authService.clearToken()
        isAuthenticated = false
        error = nil
    }
}
