# RizzGPT - AI Dating Coach

[![iOS](https://img.shields.io/badge/iOS-16.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-4.0+-green.svg)](https://developer.apple.com/xcode/swiftui/)

RizzGPT is an AI-powered dating coach app built with SwiftUI that helps users improve their dating success through personalized guidance, conversation starters, and profile optimization.

## ✨ Features

### 🎯 Core Features
- **Smart Onboarding** - Personalized setup based on dating goals and experience
- **Profile Optimizer** - AI-powered analysis and suggestions for dating profiles
- **Conversation Starters** - Generate custom opening messages and responses
- **Dating Strategy** - Personalized advice and goal tracking
- **Chat Assistant** - Real-time conversation help with tone analysis

### 🎨 UI/UX Highlights
- **Modern SwiftUI Design** - Clean, card-based interface
- **Purple/Pink Gradient Theme** - Consistent branding throughout
- **Smooth Animations** - Spring-based transitions and loading states
- **Responsive Layout** - Works beautifully on all iPhone sizes
- **Dark Mode Support** - Adaptive color schemes

## 🏗️ Architecture

### 📁 Project Structure
```
RizzGPT/
├── ContentView.swift          # Main app container with tab navigation
├── Models.swift              # Core data models and enums
├── ColorExtensions.swift     # UI theming and color extensions
├── HomeView.swift           # Welcome/dashboard screen
├── OnboardingFlow.swift     # User setup and introduction
├── ProfileOptimizerView.swift # Bio and photo analysis
├── ChatAssistantView.swift   # Conversation help
├── DatingStrategyView.swift  # Personalized dating advice
└── RizzGPTApp.swift         # App entry point
```

### 🔧 Technical Stack
- **Framework**: SwiftUI (iOS 16+)
- **Language**: Swift 5.9+
- **Data Persistence**: UserDefaults (expandable to Core Data)
- **Architecture**: MVVM with Observable Objects
- **UI Components**: Custom SwiftUI views with modifiers

## 🚀 Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 16.0+ deployment target
- Swift 5.9+

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/pkuntong/RizzGPT.git
   cd RizzGPT
   ```

2. Open in Xcode:
   ```bash
   open RizzGPT.xcodeproj
   ```

3. Build and run:
   - Select your target device/simulator
   - Press `Cmd + R` to build and run

## 📱 App Flow

1. **Onboarding** - Welcome screen, feature introduction, user setup
2. **Home Dashboard** - Feature overview and quick access
3. **Profile Optimizer** - Upload photos, edit bio, get AI feedback
4. **Chat Assistant** - Paste conversations, select tone, get suggestions
5. **Dating Strategy** - Take assessment, view personalized advice

## 🎯 Key Features Detail

### Profile Optimizer
- Mock photo upload with placeholder system
- Bio editor with character counting (500 char limit)
- AI analysis simulation with realistic feedback
- Before/after improvement suggestions
- Progress ring showing overall score (X.X/10 format)

### Conversation Starters
- Input form for match details (name, interests, attention grabber)
- Template-based opener generation (20+ realistic templates)
- Success rate indicators and explanations
- Favorite system with heart icons
- Copy-to-clipboard functionality

### Chat Assistant
- Conversation context selection (first message, ongoing, comeback, asking out)
- Tone selector (Flirty, Funny, Sincere, Thoughtful)
- Chat bubble UI for response suggestions
- Success probability percentages
- Response history tracking

### Dating Strategy
- Quick assessment questionnaire (5 questions)
- Personalized dashboard with weekly goals
- Daily tips and challenges
- Achievement badge system
- Progress tracking with circular indicators

## 🔮 Future Enhancements

### Phase 1 - AI Integration
- [ ] OpenAI API integration for real AI responses
- [ ] Image analysis for profile photo feedback
- [ ] Natural language processing for conversation analysis

### Phase 2 - Data & Persistence
- [ ] Core Data implementation
- [ ] iCloud sync for cross-device access
- [ ] Local data encryption

### Phase 3 - Premium Features
- [ ] StoreKit 2 in-app purchases
- [ ] Subscription model ($19.99/month, $199.99/year)
- [ ] Premium feature gating

### Phase 4 - Advanced Features
- [ ] Push notifications for tips and reminders
- [ ] Analytics and success tracking
- [ ] Social features and success stories

## 🛠️ Development

### Code Style
- SwiftUI best practices with proper state management
- Comprehensive use of `@State`, `@Binding`, and `@ObservableObject`
- Modular view architecture with reusable components
- Consistent naming conventions and documentation

### Testing
- Unit tests for data models and business logic
- UI tests for critical user flows
- Mock data generators for realistic testing

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📞 Contact

Pau Kuntong - [@pkuntong](https://github.com/pkuntong)

Project Link: [https://github.com/pkuntong/RizzGPT](https://github.com/pkuntong/RizzGPT)

## 🙏 Acknowledgments

- SwiftUI community for inspiration and best practices
- Apple's Human Interface Guidelines for design principles
- Dating psychology research for authentic advice content

---

*Built with ❤️ and SwiftUI*