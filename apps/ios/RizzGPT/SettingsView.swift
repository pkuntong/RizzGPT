//
//  SettingsView.swift
//  RizzGPT
//
//  Created for App Store compliance - Account Deletion
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showDeleteConfirmation = false
    @State private var showDeleteError = false
    @State private var deleteErrorMessage = ""
    @State private var isDeleting = false
    @State private var biometricsEnabled = false
    @State private var canUseBiometrics = false
    @State private var showBiometricError = false
    @State private var biometricErrorMessage = ""

    var body: some View {
        List {
            // Account Section
            Section(header: Text("Account")) {
                if let user = authService.currentUser {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.email)
                            .font(.body)
                        if let name = user.fullName {
                            Text(name)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Button(action: {
                    Task {
                        try? await authService.signOut()
                    }
                }) {
                    HStack {
                        Image(systemName: "arrow.right.square")
                        Text("Sign Out")
                    }
                }
            }

            // Security Section
            Section(header: Text("Security")) {
                if canUseBiometrics {
                    Toggle(isOn: $biometricsEnabled) {
                        HStack {
                            Image(systemName: "faceid")
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Face ID Sign In")
                                Text("Sign in quickly with Face ID")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onChange(of: biometricsEnabled) { _, newValue in
                        handleBiometricToggle(enabled: newValue)
                    }
                } else {
                    HStack {
                        Image(systemName: "faceid")
                            .foregroundColor(.secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Face ID Sign In")
                                .foregroundColor(.secondary)
                            Text("Face ID is not available on this device")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            // Referral Section
            Section(header: Text("Invite Friends")) {
                NavigationLink(destination: ReferralView()) {
                    HStack {
                        Image(systemName: "gift.fill")
                            .foregroundColor(.green)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Referral Program")
                            Text("Share RizzGPT and earn rewards")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            // Privacy Section
            Section(header: Text("Privacy")) {
                Link(destination: URL(string: "https://www.rizzgpt.dev/privacy")!) {
                    HStack {
                        Image(systemName: "hand.raised.fill")
                        Text("Privacy Policy")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Link(destination: URL(string: "https://www.rizzgpt.dev/terms")!) {
                    HStack {
                        Image(systemName: "doc.text.fill")
                        Text("Terms of Service")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Danger Zone
            Section(header: Text("Danger Zone")) {
                Button(action: {
                    showDeleteConfirmation = true
                }) {
                    HStack {
                        Image(systemName: "trash.fill")
                            .foregroundColor(.red)
                        Text("Delete Account")
                            .foregroundColor(.red)
                    }
                }
                .disabled(isDeleting)
            }

            // App Info
            Section(header: Text("About")) {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(appVersion)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete Account",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Account", role: .destructive) {
                deleteAccount()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete your account? This action cannot be undone. All your data including profile photos, conversation history, and preferences will be permanently deleted.")
        }
        .alert("Delete Account Error", isPresented: $showDeleteError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteErrorMessage)
        }
        .alert("Face ID Error", isPresented: $showBiometricError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(biometricErrorMessage)
        }
        .task {
            // Check if biometrics is available
            canUseBiometrics = await authService.canUseBiometrics()

            // Check if credentials are already saved
            if canUseBiometrics {
                biometricsEnabled = authService.getBiometricCredentials() != nil
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String
        return build.map { "\(version) (\($0))" } ?? version
    }

    private func handleBiometricToggle(enabled: Bool) {
        if enabled {
            // Check if credentials are already saved
            if authService.getBiometricCredentials() != nil {
                // Credentials exist, Face ID is already enabled
                return
            }

            // No credentials saved - user needs to sign in with password first
            biometricErrorMessage = "To enable Face ID, please sign out and sign back in with your email and password. Face ID will be automatically set up during sign-in."
            showBiometricError = true
            biometricsEnabled = false
        } else {
            // User wants to disable Face ID - clear saved credentials
            authService.clearBiometricCredentials()
        }
    }

    private func deleteAccount() {
        isDeleting = true

        Task {
            do {
                try await authService.deleteAccount()
                // User will be signed out and returned to login screen automatically
            } catch {
                await MainActor.run {
                    deleteErrorMessage = error.localizedDescription
                    showDeleteError = true
                    isDeleting = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(AuthService.shared)
    }
}
