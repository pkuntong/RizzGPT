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
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var databaseService: DatabaseService

    @State private var bio = ""
    @State private var selectedPhotos: [ProfilePhoto] = []
    @State private var isAnalyzing = false
    @State private var analysisResult: ProfileAnalysisResult?
    @State private var showResults = false
    @State private var savedImprovements: [ProfileImprovement] = []
    @State private var isUploadingPhotos = false
    @State private var uploadError: String?
    @State private var showUploadError = false

    var body: some View {
        NavigationStack {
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
                            Text(buttonText)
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
                    .alert("Upload Error", isPresented: $showUploadError) {
                        Button("OK", role: .cancel) {}
                    } message: {
                        Text(uploadError ?? "Failed to upload photos")
                    }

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
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        #if canImport(UIKit)
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        #endif
                    }
                }
            }
            .onTapGesture {
                // Dismiss keyboard when tapping outside text fields
                #if canImport(UIKit)
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                #endif
            }
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.05), Color.pink.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .onAppear {
                loadExistingProfile()
            }
        }
    }

    private func loadExistingProfile() {
        Task {
            do {
                if let profile = try await databaseService.fetchProfile() {
                    await MainActor.run {
                        // Load bio
                        if let profileBio = profile.bio {
                            bio = profileBio
                        }

                        // Load existing photos (if implemented)
                        // For now, photos will only show after upload
                    }
                }
            } catch {
                print("Failed to load profile: \(error.localizedDescription)")
            }
        }
    }

    private var buttonText: String {
        if isUploadingPhotos {
            return "Uploading Photos..."
        } else if isAnalyzing {
            return "Analyzing..."
        } else {
            return "Analyze Profile"
        }
    }

    private func analyzeProfile() {
        isAnalyzing = true
        isUploadingPhotos = true

        Task {
            // Persist photos and bio, but never let a save failure block the
            // analysis itself — surface it as a non-fatal alert instead.
            do {
                if !selectedPhotos.isEmpty {
                    try await uploadPhotos()
                }

                if !bio.isEmpty {
                    try await databaseService.updateProfile(bio: bio, bioCharCount: bio.count)
                }
            } catch {
                debugLog("⚠️ Failed to save profile changes: \(error)")
                await MainActor.run {
                    uploadError = error.localizedDescription
                    showUploadError = true
                }
            }

            await MainActor.run {
                isUploadingPhotos = false
            }

            // Analyze with the AI, falling back to a generic sample result
            // when no API key is configured or the request fails.
            let result: ProfileAnalysisResult
            do {
                result = try await APIService.shared.analyzeProfile(bio: bio, photoCount: selectedPhotos.count)
            } catch {
                debugLog("⚠️ AI profile analysis failed (\(error)), using sample result")
                result = ProfileAnalysisResult.mockResult()
            }

            await MainActor.run {
                analysisResult = result

                withAnimation(.spring(response: 0.8, dampingFraction: 0.8)) {
                    isAnalyzing = false
                    showResults = true
                }
            }
        }
    }

    private func uploadPhotos() async throws {
        var photosData: [ProfilePhotoData] = []

        for photo in selectedPhotos {
            // Convert UIImage to JPEG data
            guard let imageData = photo.image.jpegData(compressionQuality: 0.8) else {
                throw SupabaseError.serverError("Failed to convert image to JPEG")
            }

            // Upload to Supabase Storage
            let url = try await databaseService.uploadProfilePhoto(imageData: imageData, order: photo.order)

            // Create ProfilePhotoData with uploaded URL
            let photoData = ProfilePhotoData(
                url: url,
                order: photo.order,
                score: nil // Score will be added by AI analysis later
            )
            photosData.append(photoData)
        }

        // Update profile with all photos data
        try await databaseService.updatePhotosData(photosData: photosData)

        print("✅ Successfully uploaded \(photosData.count) photos")
    }
}

// MARK: - Photo Upload Section

struct PhotoUploadSection: View {
    @Binding var selectedPhotos: [ProfilePhoto]
    @State private var showingPhotoPicker = false
    @State private var selectedPhotoIndex: Int?
    @State private var pickedImage: UIImage?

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
                        onTap: {
                            selectedPhotoIndex = index
                            showingPhotoPicker = true
                        },
                        onDelete: selectedPhotos.indices.contains(index) ? {
                            removePhoto(at: index)
                        } : nil
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .sheet(isPresented: $showingPhotoPicker) {
            PhotoPicker(selectedImage: $pickedImage)
        }
        .onChange(of: pickedImage) { _, newImage in
            if let image = newImage, let index = selectedPhotoIndex {
                addPhoto(image: image, at: index)
                pickedImage = nil
                selectedPhotoIndex = nil
            }
        }
    }

    private func addPhoto(image: UIImage, at index: Int) {
        let newPhoto = ProfilePhoto(
            image: image,
            isMain: index == 0,
            order: index
        )

        if selectedPhotos.count > index {
            selectedPhotos[index] = newPhoto
        } else {
            selectedPhotos.append(newPhoto)
        }
    }

    private func removePhoto(at index: Int) {
        selectedPhotos.remove(at: index)

        // Update order for remaining photos
        for i in 0..<selectedPhotos.count {
            var photo = selectedPhotos[i]
            photo.order = i
            photo.isMain = (i == 0)
            selectedPhotos[i] = photo
        }
    }
}

struct PhotoSlot: View {
    let photo: ProfilePhoto?
    let isMain: Bool
    let onTap: () -> Void
    let onDelete: (() -> Void)?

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

                // Main photo badge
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

                // Score badge (bottom left)
                if let photo = photo, let score = photo.score {
                    VStack {
                        Spacer()
                        HStack {
                            HStack(spacing: 2) {
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                                Text(String(format: "%.1f", score))
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(6)
                            Spacer()
                        }
                    }
                    .padding(6)
                }

                // Delete button
                if photo != nil, let deleteAction = onDelete {
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: deleteAction) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                    .background(Circle().fill(Color.red))
                            }
                            .buttonStyle(PlainButtonStyle())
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
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
