# RizzGPT Implementation Roadmap

Based on code review, here's the prioritized plan to make the app production-ready.

## 🔴 Immediate - Before Release (Critical)

### 1. Error Handling UI ⏱️ 2-3 hours

**Current Issue**: Initialization errors are only printed to console, users see blank screen.

**Implementation**:
```swift
// Add to ContentView.swift
struct ContentView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        Group {
            switch authService.authState {
            case .loading:
                LoadingView()

            case .error(let error):
                ErrorView(
                    error: error,
                    retryAction: { Task { await authService.checkCurrentSession() } }
                )

            case .authenticated:
                MainTabView()

            case .unauthenticated:
                LoginView()
            }
        }
    }
}

// New ErrorView.swift
struct ErrorView: View {
    let error: SupabaseError
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            Text("Oops! Something went wrong")
                .font(.title2.bold())

            Text(error.localizedDescription)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Button("Try Again") {
                retryAction()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
```

**Files to modify**:
- [ ] ContentView.swift - Add error state handling
- [ ] New file: ErrorView.swift
- [ ] AuthService.swift - Expose initialization errors

---

### 2. Retry Logic for Network Errors ⏱️ 1-2 hours

**Implementation**:
```swift
// Add to AuthService.swift
private func executeWithRetry<T>(
    maxRetries: Int = 3,
    operation: @escaping () async throws -> T
) async throws -> T {
    var lastError: Error?

    for attempt in 1...maxRetries {
        do {
            return try await operation()
        } catch {
            lastError = error
            if attempt < maxRetries {
                let delay = Double(attempt) * 0.5 // Exponential backoff
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
    }

    throw lastError ?? SupabaseError.networkError(NSError(domain: "Unknown", code: -1))
}

// Usage in checkCurrentSession():
func checkCurrentSession() async {
    do {
        authState = .loading

        let session = try await executeWithRetry {
            try await client.auth.session
        }

        self.session = session
        // ... rest of method
    } catch {
        authState = .error(SupabaseError.networkError(error))
    }
}
```

**Files to modify**:
- [ ] AuthService.swift - Add retry helper
- [ ] DatabaseService.swift - Use retry for critical operations

---

### 3. Add Input Validation ⏱️ 1-2 hours

**Implementation**:
```swift
// Add to AuthService.swift
func validateEmail(_ email: String) -> Bool {
    let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
    let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
    return emailPredicate.evaluate(with: email)
}

func validatePassword(_ password: String) -> String? {
    if password.count < 8 {
        return "Password must be at least 8 characters"
    }
    if !password.contains(where: { $0.isNumber }) {
        return "Password must contain at least one number"
    }
    if !password.contains(where: { $0.isUppercase }) {
        return "Password must contain at least one uppercase letter"
    }
    return nil // Valid
}

// Update signUp method:
func signUp(email: String, password: String, fullName: String) async throws {
    // Validate inputs
    guard validateEmail(email) else {
        throw SupabaseError.serverError("Invalid email format")
    }

    if let passwordError = validatePassword(password) {
        throw SupabaseError.serverError(passwordError)
    }

    // ... rest of method
}
```

**Files to modify**:
- [ ] AuthService.swift - Add validation methods
- [ ] LoginView.swift - Show validation errors in real-time
- [ ] SignUpView.swift - Show validation errors

---

## 🟡 Short-term - Next Sprint (Important)

### 4. Implement Photo Upload ⏱️ 3-4 hours

**Current Issue**: Photo upload disabled due to schema mismatch.

**Implementation**:
```swift
// Fix in DatabaseService.swift
func uploadProfilePhoto(imageData: Data, photoIndex: Int) async throws -> String {
    guard let userId = authService.currentUser?.id else {
        throw SupabaseError.notAuthenticated
    }

    let fileName = "\(userId.uuidString)/photo_\(photoIndex).jpg"

    do {
        // Upload to Supabase Storage (use new API)
        let uploadPath = try await client.storage
            .from("profile-photos")
            .upload(fileName, data: imageData, options: FileOptions(upsert: true))

        // Get public URL
        let publicURL = try client.storage
            .from("profile-photos")
            .getPublicURL(path: fileName)

        // Update profile with correct schema
        var photos = profile?.photosData ?? []

        let newPhoto = ProfilePhotoData(
            url: publicURL.absoluteString,
            order: photoIndex,
            score: nil  // Will be set by AI analysis later
        )

        if photoIndex < photos.count {
            photos[photoIndex] = newPhoto
        } else {
            photos.append(newPhoto)
        }

        // Update profile
        try await updateProfile(photos: photos.map {
            ["url": $0.url, "order": $0.order, "score": $0.score as Any]
        }, photoCount: photos.count)

        return publicURL.absoluteString
    } catch {
        self.error = SupabaseError.networkError(error)
        throw self.error!
    }
}
```

**Files to modify**:
- [ ] DatabaseService.swift - Implement proper photo upload
- [ ] ProfilePhotoData handling - Match schema

---

### 5. Optimize Database Calls ⏱️ 2-3 hours

**Implementation**:
```swift
// Combine multiple updates into one
func markResponseAsUsed(responseId: UUID, suggestionIndex: Int, didGetReply: Bool) async throws {
    do {
        // Single update call with struct
        let update = ChatResponseUpdate(
            chosenIndex: suggestionIndex,
            wasSuccessful: didGetReply
        )

        try await client
            .from("chat_responses")
            .update(update)
            .eq("id", value: responseId.uuidString)
            .execute()

        // Refresh responses
        _ = try await fetchChatResponses()
    } catch {
        self.error = SupabaseError.networkError(error)
        throw self.error!
    }
}

// Add new struct
private struct ChatResponseUpdate: Encodable {
    let chosenIndex: Int?
    let wasSuccessful: Bool?

    enum CodingKeys: String, CodingKey {
        case chosenIndex = "chosen_index"
        case wasSuccessful = "was_successful"
    }
}
```

**Files to modify**:
- [ ] DatabaseService.swift - Add combined update structs
- [ ] Reduce sequential database calls

---

### 6. Add Basic Tests ⏱️ 4-5 hours

**Create test files**:

```swift
// RizzGPTTests/CodableTests.swift
import XCTest
@testable import RizzGPT

class CodableTests: XCTestCase {
    func testUserInsertEncoding() throws {
        let insert = UserInsert(
            id: UUID().uuidString,
            email: "test@example.com",
            fullName: "Test User",
            subscriptionStatus: "free",
            isTrialUsed: false,
            totalAiRequests: 0,
            dailyAiRequests: 0,
            notificationEnabled: true,
            darkModeEnabled: false,
            onboardingCompleted: false,
            onboardingStep: 0,
            referralCode: "ABC123",
            referralCount: 0
        )

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase

        let data = try encoder.encode(insert)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        XCTAssertEqual(json["email"] as? String, "test@example.com")
        XCTAssertEqual(json["full_name"] as? String, "Test User")
    }

    func testConversationInsertEncoding() throws {
        // Similar test for ConversationInsert
    }
}

// RizzGPTTests/ConcurrencyTests.swift
class ConcurrencyTests: XCTestCase {
    func testSingletonAccessFromMultipleThreads() async throws {
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<100 {
                group.addTask {
                    let service = AuthService.shared
                    XCTAssertNotNil(service)
                }
            }
        }
    }
}
```

**Files to create**:
- [ ] RizzGPTTests/CodableTests.swift
- [ ] RizzGPTTests/ConcurrencyTests.swift
- [ ] RizzGPTTests/ValidationTests.swift

---

## 🟢 Long-term - Future Enhancements (Nice to Have)

### 7. Caching Layer ⏱️ 5-6 hours

```swift
// Create CacheService.swift
@MainActor
class CacheService {
    private var profileCache: [UUID: SupabaseProfile] = [:]
    private let cacheExpiration: TimeInterval = 300 // 5 minutes

    func cacheProfile(_ profile: SupabaseProfile) {
        profileCache[profile.userId] = profile
    }

    func getCachedProfile(userId: UUID) -> SupabaseProfile? {
        return profileCache[userId]
    }
}
```

---

### 8. Analytics & Monitoring ⏱️ 3-4 hours

```swift
// Add to DatabaseService.swift
func trackAPIPerformance(operation: String, duration: TimeInterval) async {
    let metric = PerformanceMetric(
        operation: operation,
        duration: duration,
        timestamp: Date()
    )
    // Send to analytics service
}
```

---

## Implementation Priority

### Week 1 (Critical Path)
1. ✅ Error Handling UI (Day 1-2)
2. ✅ Retry Logic (Day 2)
3. ✅ Input Validation (Day 3)

### Week 2 (Important Features)
4. ✅ Photo Upload (Day 1-2)
5. ✅ Optimize Database Calls (Day 3)
6. ✅ Basic Tests (Day 4-5)

### Week 3+ (Enhancements)
7. Caching Layer
8. Analytics & Monitoring

---

## Success Metrics

### Before Release Checklist
- [ ] All initialization errors show user-friendly UI
- [ ] Network failures auto-retry up to 3 times
- [ ] Email/password validation prevents bad inputs
- [ ] Photos can be uploaded successfully
- [ ] At least 50% test coverage on critical paths

### Quality Gates
- Build must succeed ✅
- No compiler warnings on new code
- All tests must pass
- Code review approved

---

## Getting Started

**To implement priority #1 (Error Handling UI):**

```bash
# Create ErrorView
touch RizzGPT/ErrorView.swift

# Run tests after implementation
xcodebuild test -project RizzGPT.xcodeproj -scheme RizzGPT -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

**Which task would you like to start with?**
