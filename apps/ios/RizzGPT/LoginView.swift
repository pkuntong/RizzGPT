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
    @State private var authErrorMessage: String?
    @State private var showInfo = false
    @State private var showResetPassword = false
    @State private var showEmailVerification = false
    @State private var showFaceIDSetup = false
    @State private var isLoading = false
    @State private var canUseBiometrics = false

    // Validation states
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var nameError: String?
    @State private var hasAttemptedSubmit = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background to fill entire screen
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
                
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
                                VStack(alignment: .leading, spacing: 4) {
                                    TextField("Full Name", text: $fullName)
                                        .textFieldStyle(.roundedBorder)
                                        .autocapitalization(.words)
                                        .textContentType(.name)
                                        .onChange(of: fullName) { _, _ in
                                            if hasAttemptedSubmit {
                                                validateName()
                                            }
                                        }
                                    
                                    if let error = nameError {
                                        Text(error)
                                            .font(.caption)
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                TextField("Email", text: $email)
                                    .textFieldStyle(.roundedBorder)
                                    .textContentType(.emailAddress)
                                    .autocapitalization(.none)
                                    .keyboardType(.emailAddress)
                                    .onChange(of: email) { _, _ in
                                        if hasAttemptedSubmit {
                                            validateEmail()
                                        }
                                    }
                                
                                if let error = emailError {
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                SecureField("Password", text: $password)
                                    .textFieldStyle(.roundedBorder)
                                    .textContentType(isSignUp ? .newPassword : .password)
                                    .onChange(of: password) { _, _ in
                                        if hasAttemptedSubmit {
                                            validatePassword()
                                        }
                                    }
                                
                                if let error = passwordError {
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                                
                                // Password requirements for signup
                                if isSignUp && password.isEmpty == false {
                                    VStack(alignment: .leading, spacing: 4) {
                                        PasswordRequirement(
                                            text: "At least 8 characters",
                                            isMet: password.count >= 8
                                        )
                                        PasswordRequirement(
                                            text: "One uppercase letter",
                                            isMet: password.contains(where: { $0.isUppercase })
                                        )
                                        PasswordRequirement(
                                            text: "One lowercase letter",
                                            isMet: password.contains(where: { $0.isLowercase })
                                        )
                                        PasswordRequirement(
                                            text: "One number",
                                            isMet: password.contains(where: { $0.isNumber })
                                        )
                                    }
                                    .font(.caption)
                                    .padding(.top, 4)
                                }
                            }
                            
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
                        if canUseBiometrics && authService.getBiometricCredentials() != nil {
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
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(authErrorMessage ?? "An error occurred. Please try again.")
            }
            .alert("Heads Up", isPresented: $showInfo) {
                Button("OK", role: .cancel) {
                    authService.infoMessage = nil
                }
            } message: {
                Text(authService.infoMessage ?? "")
            }
            .onReceive(authService.$infoMessage) { message in
                showInfo = message != nil
            }
            .alert("Sign Up Complete!", isPresented: $showEmailVerification) {
                Button("Got it!", role: .cancel) {
                    // Switch back to sign in view
                    isSignUp = false
                    // Keep email filled in for convenience
                    password = ""
                    fullName = ""
                }
            } message: {
                Text("Check your email for a confirmation link. After clicking the link, return here and sign in with your email and password.")
            }
            .alert("Face ID Enabled", isPresented: $showFaceIDSetup) {
                Button("Got it!", role: .cancel) {}
            } message: {
                Text("Face ID sign-in has been set up successfully! Next time you can sign in quickly using Face ID.")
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
        // Use validation instead of simple checks
        if !hasAttemptedSubmit {
            // Before first submit, just check if fields aren't empty
            if isSignUp {
                return !email.isEmpty && !password.isEmpty && !fullName.isEmpty
            } else {
                return !email.isEmpty && !password.isEmpty
            }
        }

        // After first submit attempt, check validation errors
        if isSignUp {
            return emailError == nil && passwordError == nil && nameError == nil
        } else {
            return emailError == nil && passwordError == nil
        }
    }

    private func handleAuth() {
        // Validate all fields first
        guard validateAll() else {
            return // Don't proceed if validation fails
        }

        isLoading = true

        Task {
            do {
                if isSignUp {
                    let result = try await authService.signUp(email: email, password: password, fullName: fullName)

                    await MainActor.run {
                        // Check the result
                        switch result {
                        case .success:
                            // User is signed in immediately (email confirmation disabled)
                            // Do nothing, authentication state will update automatically
                            break

                        case .emailVerificationRequired:
                            // Show success message about email verification
                            showEmailVerification = true
                        }
                    }
                } else {
                    // Save credentials if Face ID setup succeeds
                    let hadBiometricsEnabledBefore = authService.getBiometricCredentials() != nil

                    try await authService.signIn(email: email, password: password)

                    // Check if Face ID was just set up (didn't have it before, but has it now)
                    await MainActor.run {
                        if !hadBiometricsEnabledBefore && canUseBiometrics && authService.getBiometricCredentials() != nil {
                            showFaceIDSetup = true
                        }
                    }
                }
            } catch {
                debugLog("Authentication error: \(error)")
                let errorMessage = error.localizedDescription

                await MainActor.run {
                    // Check if this is the email verification error (shouldn't happen now, but keep as fallback)
                    if errorMessage.contains("check your email") || errorMessage.contains("confirm your account") {
                        showEmailVerification = true
                    } else {
                        authErrorMessage = errorMessage
                        showError = true
                    }
                }
            }
            await MainActor.run {
                isLoading = false
            }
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
                        debugLog("Apple Sign-In error: \(error)")
                        await MainActor.run {
                            authErrorMessage = error.localizedDescription
                            showError = true
                        }
                    }
                    await MainActor.run {
                        isLoading = false
                    }
                }
            } else {
                debugLog("Failed to get Apple ID credential")
                authErrorMessage = "Could not read your Apple ID credential. Please try again."
                showError = true
            }
        case .failure(let error):
            debugLog("Apple Sign-In failed: \(error)")
            // Don't show error for user cancellation
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                authErrorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    private func handleBiometricAuth() {
        isLoading = true
        Task {
            do {
                try await authService.signInWithBiometrics()
            } catch {
                debugLog("Biometric authentication error: \(error)")
                await MainActor.run {
                    authErrorMessage = error.localizedDescription
                    showError = true
                }
            }
            await MainActor.run {
                isLoading = false
            }
        }
    }


    // MARK: - Validation Methods

    private func validateEmail() {
        let result = authService.validateEmail(email)
        emailError = result.errorMessage
    }

    private func validatePassword() {
        if isSignUp {
            let result = authService.validatePassword(password)
            passwordError = result.errorMessage
        } else {
            // For sign in, just check if it's not empty
            passwordError = password.isEmpty ? "Password is required" : nil
        }
    }

    private func validateName() {
        let result = authService.validateFullName(fullName)
        nameError = result.errorMessage
    }

    private func validateAll() -> Bool {
        hasAttemptedSubmit = true

        validateEmail()
        validatePassword()

        if isSignUp {
            validateName()
            return emailError == nil && passwordError == nil && nameError == nil
        } else {
            return emailError == nil && passwordError == nil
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
        NavigationStack {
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

// MARK: - Password Requirement View

struct PasswordRequirement: View {
    let text: String
    let isMet: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .font(.caption)
                .foregroundColor(isMet ? .green : .secondary)

            Text(text)
                .foregroundColor(isMet ? .green : .secondary)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService.shared)
}
