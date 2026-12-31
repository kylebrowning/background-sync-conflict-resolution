//
//  LoginView.swift
//  Landmarks
//
//  Authentication view with email/password fields
//  and a toggle between sign in and sign up modes.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthStore.self) private var authStore
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Header
            VStack(spacing: 8) {
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)

                Text("Landmarks")
                    .font(.largeTitle.bold())

                Text(isSignUp ? "Create your account" : "Sign in to continue")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // Form fields
            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(.fill.tertiary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                SecureField("Password", text: $password)
                    .textContentType(isSignUp ? .newPassword : .password)
                    .padding()
                    .background(.fill.tertiary)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(.horizontal)

            // Error message
            if let error = authStore.error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            // Submit button
            Button {
                Task {
                    if isSignUp {
                        await authStore.signup(email: email, password: password)
                    } else {
                        await authStore.login(email: email, password: password)
                    }
                }
            } label: {
                if authStore.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text(isSignUp ? "Sign Up" : "Sign In")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(email.isEmpty || password.isEmpty || authStore.isLoading)
            .padding(.horizontal)

            // Toggle mode
            Button {
                isSignUp.toggle()
            } label: {
                if isSignUp {
                    Text("Already have an account? **Sign In**")
                } else {
                    Text("Don't have an account? **Sign Up**")
                }
            }
            .font(.footnote)

            Spacer()
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthStore(authService: .preview))
}
