//
//  EnhancedProfileOptimizerView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct EnhancedProfileOptimizerView: View {
    @State private var bio = ""
    @State private var selectedPhotos: [ProfilePhoto] = []
    @State private var isAnalyzing = false
    @State private var analysisResult: ProfileAnalysisResult?
    @State private var showResults = false
    @State private var savedImprovements: [ProfileImprovement] = []

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.purple.opacity(0.2), .pink.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)

                            Image(systemName: "sparkles")
                                .font(.system(size: 40))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.purple, .pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }

                        Text("Profile Optimizer")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("AI-powered analysis for maximum appeal")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)

                    // Photo Upload Section
                    PhotoUploadSection(selectedPhotos: $selectedPhotos)

                    // Bio Editor Section
                    BioEditorSection(bio: $bio)

                    // Analyze Button
                    Button(action: analyzeProfile) {
                        HStack {
                            if isAnalyzing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.9)
                            }
                            Text(isAnalyzing ? "Analyzing..." : "Analyze Profile")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: bio.isEmpty && selectedPhotos.isEmpty ? [.gray, .gray.opacity(0.8)] : [.purple, .pink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: bio.isEmpty && selectedPhotos.isEmpty ? .clear : .purple.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .disabled(isAnalyzing || (bio.isEmpty && selectedPhotos.isEmpty))
                    .padding(.horizontal)

                    // Results Section
                    if showResults, let result = analysisResult {
                        VStack(spacing: 20) {
                            ProfileScoreView(score: result.overallScore)
                            FeedbackSection(feedback: result.feedback)
                            ImprovementsSection(
                                improvements: result.improvements,
                                savedImprovements: $savedImprovements
                            )
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Profile")
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.05), Color.pink.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
        }
    }

    private func analyzeProfile() {
        isAnalyzing = true

        // Simulate AI analysis
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            analysisResult = ProfileAnalysisResult.mockResult()

            withAnimation(.spring(response: 0.8, dampingFraction: 0.8)) {
                isAnalyzing = false
                showResults = true
            }
        }
    }
}

// MARK: - Photo Upload Section

struct PhotoUploadSection: View {
    @Binding var selectedPhotos: [ProfilePhoto]
    private let photoSlots = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Photos")
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                Text("\(selectedPhotos.count)/\(photoSlots)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(0..<photoSlots, id: \.self) { index in
                    PhotoSlot(
                        photo: selectedPhotos.indices.contains(index) ? selectedPhotos[index] : nil,
                        isMain: index == 0,
                        onTap: { addPhoto(at: index) }
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private func addPhoto(at index: Int) {
        let newPhoto = ProfilePhoto(
            image: UIImage(systemName: "person.fill")!,
            isMain: selectedPhotos.isEmpty
        )

        if selectedPhotos.count > index {
            selectedPhotos[index] = newPhoto
        } else {
            selectedPhotos.append(newPhoto)
        }
    }
}

struct PhotoSlot: View {
    let photo: ProfilePhoto?
    let isMain: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                if let photo = photo {
                    Image(uiImage: photo.image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 100)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.purple.opacity(0.1))
                        .frame(height: 100)
                        .overlay(
                            VStack(spacing: 4) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.purple)
                                if isMain {
                                    Text("Main")
                                        .font(.caption2)
                                        .foregroundColor(.purple)
                                }
                            }
                        )
                }

                if isMain && photo != nil {
                    VStack {
                        HStack {
                            Text("MAIN")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.purple)
                                .cornerRadius(6)
                            Spacer()
                        }
                        Spacer()
                    }
                    .padding(6)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Bio Editor Section

struct BioEditorSection: View {
    @Binding var bio: String
    private let maxCharacters = 500

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bio")
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                Text("\(bio.count)/\(maxCharacters)")
                    .font(.caption)
                    .foregroundColor(bio.count > maxCharacters ? .red : .secondary)
            }

            ZStack(alignment: .topLeading) {
                TextEditor(text: $bio)
                    .frame(minHeight: 120)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                    )

                if bio.isEmpty {
                    Text("Tell potential matches about yourself, your interests, and what you're looking for...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.top, 16)
                        .allowsHitTesting(false)
                }
            }

            if bio.count > maxCharacters {
                Text("Bio exceeds maximum length")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Profile Score View

struct ProfileScoreView: View {
    let score: Double
    @State private var animateScore = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Your Profile Score")
                .font(.headline)
                .fontWeight(.semibold)

            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                    .frame(width: 140, height: 140)

                // Progress circle
                Circle()
                    .trim(from: 0, to: animateScore ? CGFloat(score / 10.0) : 0)
                    .stroke(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 1.0, dampingFraction: 0.7), value: animateScore)

                VStack(spacing: 4) {
                    Text(String(format: "%.1f", score))
                        .font(.system(size: 42, weight: .bold))
                    Text("/ 10")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }
            .onAppear {
                animateScore = true
            }

            Text(scoreDescription)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var scoreDescription: String {
        switch score {
        case 8.0...10.0:
            return "Excellent! Your profile stands out"
        case 6.0..<8.0:
            return "Good! Some small improvements will help"
        case 4.0..<6.0:
            return "Average. Let's make it shine!"
        default:
            return "Needs work. Big potential for improvement"
        }
    }
}

// MARK: - Feedback Section

struct FeedbackSection: View {
    let feedback: [ProfileFeedback]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Detailed Feedback")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(feedback.indices, id: \.self) { index in
                FeedbackCard(feedback: feedback[index])
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct FeedbackCard: View {
    let feedback: ProfileFeedback

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: feedback.icon)
                .font(.title3)
                .foregroundColor(feedback.isPositive ? .green : .orange)

            VStack(alignment: .leading, spacing: 4) {
                Text(feedback.category)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(feedback.message)
                    .font(.body)
                    .foregroundColor(.secondary)

                // Score bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 4)
                            .cornerRadius(2)

                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * CGFloat(feedback.score), height: 4)
                            .cornerRadius(2)
                    }
                }
                .frame(height: 4)
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Improvements Section

struct ImprovementsSection: View {
    let improvements: [ProfileImprovement]
    @Binding var savedImprovements: [ProfileImprovement]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Suggested Improvements")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(improvements) { improvement in
                ImprovementCard(
                    improvement: improvement,
                    isSaved: savedImprovements.contains(where: { $0.id == improvement.id }),
                    onSave: {
                        if !savedImprovements.contains(where: { $0.id == improvement.id }) {
                            savedImprovements.append(improvement)
                        }
                    }
                )
            }

            if !savedImprovements.isEmpty {
                Button(action: {}) {
                    HStack {
                        Text("Apply All Improvements")
                            .font(.headline)
                        Image(systemName: "checkmark.circle.fill")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.green, .green.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct ImprovementCard: View {
    let improvement: ProfileImprovement
    let isSaved: Bool
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(improvement.category)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Spacer()

                HStack(spacing: 4) {
                    Circle()
                        .fill(improvement.impact.color)
                        .frame(width: 8, height: 8)
                    Text(improvement.impact.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Text("Before:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(improvement.before)
                        .font(.caption)
                }

                Divider()

                HStack(alignment: .top) {
                    Text("After:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(improvement.after)
                        .font(.caption)
                        .fontWeight(.medium)
                }
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.5))
            .cornerRadius(8)

            Button(action: onSave) {
                HStack {
                    Image(systemName: isSaved ? "checkmark.circle.fill" : "square.and.arrow.down")
                    Text(isSaved ? "Saved" : "Save Improvement")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundColor(isSaved ? .green : .purple)
            }
            .disabled(isSaved)
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.3))
        .cornerRadius(12)
    }
}

#Preview {
    EnhancedProfileOptimizerView()
}
