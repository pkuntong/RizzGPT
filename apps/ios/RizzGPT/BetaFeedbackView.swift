//
//  BetaFeedbackView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct BetaFeedbackView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var analytics: AnalyticsService

    @State private var feedbackType: FeedbackType = .bug
    @State private var title = ""
    @State private var description = ""
    @State private var priority: FeedbackPriority = .medium
    @State private var isSubmitting = false
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""

    var currentScreen: String = "Unknown"

    var body: some View {
        NavigationStack {
            Form {
                // Feedback Type
                Section {
                    Picker("Type", selection: $feedbackType) {
                        ForEach(FeedbackType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("What would you like to share?")
                }

                // Title
                Section {
                    TextField("Quick summary...", text: $title)
                } header: {
                    Text("Title")
                }

                // Description
                Section {
                    TextEditor(text: $description)
                        .frame(minHeight: 120)
                } header: {
                    Text("Details")
                } footer: {
                    Text("The more details you provide, the better we can help!")
                        .font(.caption)
                }

                // Priority (only for bugs)
                if feedbackType == .bug {
                    Section {
                        Picker("Priority", selection: $priority) {
                            ForEach(FeedbackPriority.allCases, id: \.self) { p in
                                Text(p.displayName).tag(p)
                            }
                        }
                        .pickerStyle(.segmented)
                    } header: {
                        Text("How critical is this bug?")
                    }
                }

                // Context Info
                Section {
                    HStack {
                        Text("Current Screen")
                        Spacer()
                        Text(currentScreen)
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("App Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Context (automatically included)")
                }

                // Submit Button
                Section {
                    Button(action: submitFeedback) {
                        HStack {
                            Spacer()
                            if isSubmitting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            } else {
                                Text("Submit Feedback")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(title.isEmpty || description.isEmpty || isSubmitting)
                }
            }
            .navigationTitle("Beta Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Feedback Sent! 🎉", isPresented: $showSuccess) {
                Button("Done") {
                    dismiss()
                }
            } message: {
                Text("Thank you for helping us improve RizzGPT!")
            }
            .alert("Submission Failed", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
        .onAppear {
            Task {
                await analytics.trackScreen("BetaFeedback")
            }
        }
    }

    private func submitFeedback() {
        guard !title.isEmpty && !description.isEmpty else { return }

        isSubmitting = true

        Task {
            do {
                try await analytics.submitFeedback(
                    type: feedbackType.rawValue,
                    title: title,
                    description: description,
                    priority: priority.rawValue,
                    screenName: currentScreen
                )

                await MainActor.run {
                    isSubmitting = false
                    showSuccess = true
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

// MARK: - Feedback Types

enum FeedbackType: String, CaseIterable {
    case bug = "bug"
    case feature = "feature_request"
    case improvement = "improvement"
    case praise = "praise"
    case other = "other"

    var displayName: String {
        switch self {
        case .bug: return "Bug"
        case .feature: return "Feature"
        case .improvement: return "Improve"
        case .praise: return "Praise"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .bug: return "🐛"
        case .feature: return "✨"
        case .improvement: return "⚡️"
        case .praise: return "❤️"
        case .other: return "💬"
        }
    }
}

enum FeedbackPriority: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"

    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }
}

// MARK: - Preview

#Preview {
    BetaFeedbackView(currentScreen: "Chat")
        .environmentObject(AnalyticsService.shared)
}
