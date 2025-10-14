//
//  LoginView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var fullName = ""
    @State private var isSignUp = false
    @State private var showError = false
    @State private var showResetPassword = false
    @State private var isLoading = false
    @State private var canUseBiometrics = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo and title
                    VStack(spacing: 12) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("RizzGPT")
                            .font(.system(size: 36, weight: .bold))

                        Text("Your AI Dating Coach")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 32)

                    // Form fields
                    VStack(spacing: 16) {
                        if isSignUp {
                            TextField("Full Name", text: $fullName)
                                .textFieldStyle(.roundedBorder)
                                .autocapitalization(.words)
                                .textContentType(.name)
                        }

                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)

                        SecureField("Password", text: $password)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(isSignUp ? .newPassword : .password)

                        if !isSignUp {
                            HStack {
                                Spacer()
                                Button("Forgot Password?") {
                                    showResetPassword = true
                                }
                                .font(.footnote)
                                .foregroundColor(.purple)
                            }
                        }
                    }
                    .disabled(isLoading)

                    // Main action button
                    Button {
                        handleAuth()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                        } else {
                            Text(isSignUp ? "Sign Up" : "Sign In")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(isLoading || !isFormValid)
                    .opacity(isFormValid ? 1.0 : 0.6)

                    // Toggle sign up/sign in
                    Button {
                        withAnimation {
                            isSignUp.toggle()
                            email = ""
                            password = ""
                            fullName = ""
                        }
                    } label: {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                            .font(.footnote)
                            .foregroundColor(.purple)
                    }
                    .disabled(isLoading)

                    // Divider
                    HStack {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray.opacity(0.3))
                        Text("or")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.gray.opacity(0.3))
                    }
                    .padding(.vertical, 8)

                    // Apple Sign In
                    SignInWithAppleButton(
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            handleAppleSignIn(result)
                        }
                    )
                    .frame(height: 50)
                    .cornerRadius(12)
                    .disabled(isLoading)

                    // Biometric sign in (if available and credentials saved)
                    if canUseBiometrics {
                        Button {
                            handleBiometricAuth()
                        } label: {
                            HStack {
                                Image(systemName: "faceid")
                                Text("Sign in with Face ID")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.gray.opacity(0.1))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                        .disabled(isLoading)
                    }

                    Spacer()
                }
                .padding(24)
            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(authService.error?.localizedDescription ?? "An error occurred")
            }
            .sheet(isPresented: $showResetPassword) {
                PasswordResetSheet(email: $email)
            }
            .task {
                canUseBiometrics = await authService.canUseBiometrics()
            }
        }
    }

    private var isFormValid: Bool {
        if isSignUp {
            return !email.isEmpty &&
                   !password.isEmpty &&
                   !fullName.isEmpty &&
                   password.count >= 6 &&
                   email.contains("@")
        } else {
            return !email.isEmpty &&
                   !password.isEmpty &&
                   email.contains("@")
        }
    }

    private func handleAuth() {
        isLoading = true

        Task {
            do {
                if isSignUp {
                    try await authService.signUp(email: email, password: password, fullName: fullName)
                } else {
                    try await authService.signIn(email: email, password: password)
                }
            } catch {
                showError = true
            }
            isLoading = false
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                isLoading = true
                Task {
                    do {
                        try await authService.signInWithApple(credential: credential)
                    } catch {
                        showError = true
                    }
                    isLoading = false
                }
            }
        case .failure:
            showError = true
        }
    }

    private func handleBiometricAuth() {
        isLoading = true
        Task {
            do {
                try await authService.signInWithBiometrics()
            } catch {
                showError = true
            }
            isLoading = false
        }
    }
}

// MARK: - Password Reset Sheet

struct PasswordResetSheet: View {
    @Binding var email: String
    @Environment(\.dismiss) var dismiss
    @State private var resetEmail = ""
    @State private var isLoading = false
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Enter your email address and we'll send you a link to reset your password.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 32)

                TextField("Email", text: $resetEmail)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)

                Button {
                    handleResetPassword()
                } label: {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Text("Send Reset Link")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .disabled(isLoading || resetEmail.isEmpty || !resetEmail.contains("@"))
                .opacity(resetEmail.isEmpty || !resetEmail.contains("@") ? 0.6 : 1.0)

                Spacer()
            }
            .padding(24)
            .navigationTitle("Reset Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success", isPresented: $showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Password reset link has been sent to your email.")
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
        .onAppear {
            resetEmail = email
        }
    }

    private func handleResetPassword() {
        isLoading = true

        Task {
            do {
                try await AuthService.shared.resetPassword(email: resetEmail)
                showSuccess = true
                email = resetEmail // Update parent email
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService.shared)
}
