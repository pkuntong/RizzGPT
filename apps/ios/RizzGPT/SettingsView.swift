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
                    Text("1.0")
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
    NavigationView {
        SettingsView()
            .environmentObject(AuthService.shared)
    }
}
