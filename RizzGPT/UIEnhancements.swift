//
//  UIEnhancements.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
import UIKit

// MARK: - Haptic Feedback Manager

class HapticManager {
    static let shared = HapticManager()

    private init() {}

    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }

    func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    // Convenience methods
    func success() {
        notification(type: .success)
    }

    func error() {
        notification(type: .error)
    }

    func warning() {
        notification(type: .warning)
    }

    func lightImpact() {
        impact(style: .light)
    }

    func mediumImpact() {
        impact(style: .medium)
    }

    func heavyImpact() {
        impact(style: .heavy)
    }
}

// MARK: - Custom Animations

extension Animation {
    static var smoothSpring: Animation {
        .spring(response: 0.4, dampingFraction: 0.75)
    }

    static var bouncySpring: Animation {
        .spring(response: 0.6, dampingFraction: 0.65)
    }

    static var gentleSpring: Animation {
        .spring(response: 0.5, dampingFraction: 0.85)
    }
}

// MARK: - Animated Button Style

struct AnimatedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.smoothSpring, value: configuration.isPressed)
    }
}

// MARK: - Shimmer Effect

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [
                        .clear,
                        .white.opacity(0.3),
                        .clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .mask(content)
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 300
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerEffect())
    }
}

// MARK: - Pulse Animation

struct PulseAnimation: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.1 : 1.0)
            .opacity(isPulsing ? 0.8 : 1.0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.0)
                    .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    func pulse() -> some View {
        modifier(PulseAnimation())
    }
}

// MARK: - Slide-in Animation

struct SlideInModifier: ViewModifier {
    let delay: Double
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .offset(y: isVisible ? 0 : 20)
            .opacity(isVisible ? 1 : 0)
            .onAppear {
                withAnimation(
                    .smoothSpring
                    .delay(delay)
                ) {
                    isVisible = true
                }
            }
    }
}

extension View {
    func slideIn(delay: Double = 0) -> some View {
        modifier(SlideInModifier(delay: delay))
    }
}

// MARK: - Card Style

struct CardStyle: ViewModifier {
    let backgroundColor: Color
    let shadowRadius: CGFloat

    init(
        backgroundColor: Color = Color(UIColor.secondarySystemBackground),
        shadowRadius: CGFloat = 5
    ) {
        self.backgroundColor = backgroundColor
        self.shadowRadius = shadowRadius
    }

    func body(content: Content) -> some View {
        content
            .padding()
            .background(backgroundColor)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: shadowRadius, x: 0, y: 2)
    }
}

extension View {
    func cardStyle(
        backgroundColor: Color = Color(UIColor.secondarySystemBackground),
        shadowRadius: CGFloat = 5
    ) -> some View {
        modifier(CardStyle(backgroundColor: backgroundColor, shadowRadius: shadowRadius))
    }
}

// MARK: - Gradient Button Style

struct GradientButtonStyle: ButtonStyle {
    let colors: [Color]
    let isEnabled: Bool

    init(colors: [Color] = [.pink, .purple], isEnabled: Bool = true) {
        self.colors = colors
        self.isEnabled = isEnabled
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: isEnabled ? colors : [.gray],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .opacity(configuration.isPressed ? 0.8 : 1.0)
            )
            .cornerRadius(16)
            .shadow(
                color: isEnabled ? colors.first?.opacity(0.3) ?? .clear : .clear,
                radius: 10,
                x: 0,
                y: 5
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.smoothSpring, value: configuration.isPressed)
    }
}

extension View {
    func gradientButtonStyle(colors: [Color] = [.pink, .purple], isEnabled: Bool = true) -> some View {
        self.buttonStyle(GradientButtonStyle(colors: colors, isEnabled: isEnabled))
    }
}

// MARK: - Loading State

struct LoadingView: View {
    let message: String

    init(_ message: String = "Loading...") {
        self.message = message
    }

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .purple))
                .scaleEffect(1.5)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground).opacity(0.9))
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple.opacity(0.5), .pink.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)

                Text(message)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                }
                .gradientButtonStyle()
                .padding(.horizontal, 48)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Success Animation

struct SuccessCheckmark: View {
    @State private var trimEnd: CGFloat = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.green, lineWidth: 4)
                .frame(width: 80, height: 80)

            Path { path in
                path.move(to: CGPoint(x: 30, y: 50))
                path.addLine(to: CGPoint(x: 45, y: 65))
                path.addLine(to: CGPoint(x: 70, y: 35))
            }
            .trim(from: 0, to: trimEnd)
            .stroke(Color.green, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            .frame(width: 80, height: 80)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                trimEnd = 1
            }
            HapticManager.shared.success()
        }
    }
}

// MARK: - Accessibility Enhancements

extension View {
    func accessibleButton(label: String, hint: String? = nil, traits: AccessibilityTraits = .isButton) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(traits)
    }
}

// MARK: - Dark Mode Support

extension Color {
    static let adaptiveBackground = Color(UIColor.systemBackground)
    static let adaptiveSecondaryBackground = Color(UIColor.secondarySystemBackground)
    static let adaptiveTertiaryBackground = Color(UIColor.tertiarySystemBackground)
    static let adaptiveText = Color(UIColor.label)
    static let adaptiveSecondaryText = Color(UIColor.secondaryLabel)

    // Brand Colors with Dark Mode Support
    static let brandPrimary = Color("BrandPrimary", bundle: nil) // Falls back to purple
    static let brandSecondary = Color("BrandSecondary", bundle: nil) // Falls back to pink
}

// MARK: - Responsive Spacing

struct ResponsiveSpacing {
    static func padding(for screenWidth: CGFloat) -> CGFloat {
        switch screenWidth {
        case ..<375: return 12
        case 375..<414: return 16
        default: return 20
        }
    }

    static func fontSize(for screenWidth: CGFloat, base: CGFloat) -> CGFloat {
        switch screenWidth {
        case ..<375: return base * 0.9
        case 375..<414: return base
        default: return base * 1.1
        }
    }
}

// MARK: - Performance Optimizations

struct LazyView<Content: View>: View {
    let build: () -> Content

    init(_ build: @autoclosure @escaping () -> Content) {
        self.build = build
    }

    var body: Content {
        build()
    }
}

// MARK: - Custom Transitions

extension AnyTransition {
    static var slideAndFade: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    static var scaleAndFade: AnyTransition {
        .scale.combined(with: .opacity)
    }

    static var popIn: AnyTransition {
        .scale(scale: 0.8).combined(with: .opacity)
    }
}

// MARK: - Keyboard Handling

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func onKeyboardDismiss(perform action: @escaping () -> Void) -> some View {
        self.onTapGesture {
            hideKeyboard()
            action()
        }
    }
}

// MARK: - Dynamic Type Support

extension View {
    func dynamicTypeSize(min: DynamicTypeSize = .xSmall, max: DynamicTypeSize = .xxxLarge) -> some View {
        self.dynamicTypeSize(min...max)
    }
}
