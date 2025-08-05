//
//  PremiumDesignSystem.swift
//  Planning Manager
//
//  Premium Design System - Niveau 4+ étoiles App Store
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UIKit

// MARK: - Premium Color Palette
extension Color {
    // Couleurs primaires premium - Inspirées d'Apple
    static let premiumBlue = Color(red: 0.0, green: 0.478, blue: 1.0)          // SF Blue
    static let premiumIndigo = Color(red: 0.345, green: 0.337, blue: 0.839)    // SF Indigo
    static let premiumPurple = Color(red: 0.686, green: 0.321, blue: 0.871)    // SF Purple
    static let premiumTeal = Color(red: 0.187, green: 0.691, blue: 0.78)       // SF Teal
    static let premiumMint = Color(red: 0.0, green: 0.78, blue: 0.746)         // SF Mint
    static let premiumGreen = Color(red: 0.298, green: 0.85, blue: 0.392)      // SF Green
    static let premiumYellow = Color(red: 1.0, green: 0.8, blue: 0.0)          // SF Yellow
    static let premiumOrange = Color(red: 1.0, green: 0.584, blue: 0.0)        // SF Orange
    static let premiumRed = Color(red: 1.0, green: 0.231, blue: 0.188)         // SF Red
    
    // Système de couleurs adaptatif (Light/Dark Mode)
    static let systemBackground = Color(.systemBackground)
    static let secondarySystemBackground = Color(.secondarySystemBackground)
    static let tertiarySystemBackground = Color(.tertiarySystemBackground)
    static let systemGroupedBackground = Color(.systemGroupedBackground)
    static let secondarySystemGroupedBackground = Color(.secondarySystemGroupedBackground)
    
    // Texte adaptatif
    static let label = Color(.label)
    static let secondaryLabel = Color(.secondaryLabel)
    static let tertiaryLabel = Color(.tertiaryLabel)
    static let quaternaryLabel = Color(.quaternaryLabel)
    
    // Couleurs spécialisées
    static let separator = Color(.separator)
    static let opaqueSeparator = Color(.opaqueSeparator)
    static let link = Color(.link)
    static let placeholderText = Color(.placeholderText)
    
    // Couleurs thématiques de l'app
    static let workBlue = premiumBlue
    static let splitPurple = premiumPurple
    static let successGreen = premiumGreen
    static let warningOrange = premiumOrange
    static let errorRed = premiumRed
    static let neutralGray = Color(.systemGray3)
}

// MARK: - Advanced Typography System
extension Font {
    // Hiérarchie typographique Apple
    static let largeTitle = Font.largeTitle.weight(.bold)
    static let title1 = Font.title.weight(.bold)
    static let title2 = Font.title2.weight(.semibold)
    static let title3 = Font.title3.weight(.medium)
    static let headline = Font.headline
    static let body = Font.body
    static let callout = Font.callout
    static let subheadline = Font.subheadline
    static let footnote = Font.footnote
    static let caption1 = Font.caption
    static let caption2 = Font.caption2
    
    // Fonts personnalisés pour l'app
    static let heroTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let sectionTitle = Font.system(size: 20, weight: .semibold, design: .default)
    static let cardTitle = Font.system(size: 16, weight: .medium, design: .default)
    static let bodyText = Font.system(size: 15, weight: .regular, design: .default)
    static let captionText = Font.system(size: 13, weight: .medium, design: .default)
    static let buttonText = Font.system(size: 16, weight: .semibold, design: .default)
}

// MARK: - Advanced Spacing System
enum PremiumSpacing {
    static let micro: CGFloat = 2
    static let tiny: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let regular: CGFloat = 16
    static let large: CGFloat = 20
    static let extraLarge: CGFloat = 24
    static let huge: CGFloat = 32
    static let massive: CGFloat = 40
    static let gigantic: CGFloat = 48
}

// MARK: - Corner Radius System
enum PremiumCornerRadius {
    static let tiny: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let extraLarge: CGFloat = 20
    static let huge: CGFloat = 24
    static let capsule: CGFloat = 50
}

// MARK: - Shadow System
struct PremiumShadow {
    static let soft = Shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    static let medium = Shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 4)
    static let strong = Shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 6)
    static let dramatic = Shadow(color: .black.opacity(0.25), radius: 24, x: 0, y: 12)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Premium Animations
struct PremiumAnimation {
    static let quick = Animation.easeInOut(duration: 0.2)
    static let smooth = Animation.easeInOut(duration: 0.3)
    static let gentle = Animation.easeInOut(duration: 0.4)
    static let spring = Animation.spring(response: 0.6, dampingFraction: 0.8)
    static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6)
}

// MARK: - Premium View Modifiers
struct PremiumCard: ViewModifier {
    let backgroundColor: Color
    let cornerRadius: CGFloat
    let shadow: Shadow
    
    init(
        backgroundColor: Color = .systemBackground,
        cornerRadius: CGFloat = PremiumCornerRadius.medium,
        shadow: Shadow = PremiumShadow.soft
    ) {
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.shadow = shadow
    }
    
    func body(content: Content) -> some View {
        content
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .shadow(
                color: shadow.color,
                radius: shadow.radius,
                x: shadow.x,
                y: shadow.y
            )
    }
}

struct PremiumButton: ViewModifier {
    enum Style {
        case primary, secondary, tertiary, destructive, success
    }
    
    enum Size {
        case small, medium, large
    }
    
    let style: Style
    let size: Size
    let isDisabled: Bool
    
    init(style: Style = .primary, size: Size = .medium, isDisabled: Bool = false) {
        self.style = style
        self.size = size
        self.isDisabled = isDisabled
    }
    
    private var backgroundColor: Color {
        if isDisabled { return .quaternaryLabel }
        
        switch style {
        case .primary: return Color.workBlue
        case .secondary: return .secondarySystemBackground
        case .tertiary: return .clear
        case .destructive: return .errorRed
        case .success: return .successGreen
        }
    }
    
    private var foregroundColor: Color {
        if isDisabled { return .tertiaryLabel }
        
        switch style {
        case .primary, .destructive, .success: return .white
        case .secondary: return .label
        case .tertiary: return Color.workBlue
        }
    }
    
    private var padding: EdgeInsets {
        switch size {
        case .small: return EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
        case .medium: return EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
        case .large: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        }
    }
    
    func body(content: Content) -> some View {
        content
            .font(.buttonText)
            .foregroundColor(foregroundColor)
            .padding(padding)
            .background(backgroundColor)
            .cornerRadius(PremiumCornerRadius.medium)
            .opacity(isDisabled ? 0.6 : 1.0)
            .scaleEffect(isDisabled ? 0.98 : 1.0)
            .animation(PremiumAnimation.quick, value: isDisabled)
    }
}

// MARK: - Progress Bar Premium
struct PremiumProgressBar: View {
    let currentStep: Int
    let totalSteps: Int
    let stepTitles: [String]
    
    var body: some View {
        VStack(spacing: PremiumSpacing.medium) {
            // Titre de l'étape courante
            Text(stepTitles[currentStep - 1])
                .font(.sectionTitle)
                .foregroundColor(.label)
                .multilineTextAlignment(.center)
                .animation(PremiumAnimation.gentle, value: currentStep)
            
            // Barre de progression minimaliste
            HStack(spacing: PremiumSpacing.small) {
                ForEach(1...totalSteps, id: \.self) { step in
                    Circle()
                        .fill(stepColor(for: step))
                        .frame(width: circleSize(for: step), height: circleSize(for: step))
                        .overlay(
                            stepIcon(for: step)
                                .font(.system(size: iconSize(for: step), weight: .semibold))
                                .foregroundColor(iconColor(for: step))
                        )
                        .scaleEffect(step == currentStep ? 1.1 : 1.0)
                        .animation(PremiumAnimation.spring, value: currentStep)
                    
                    if step < totalSteps {
                        Capsule()
                            .fill(step < currentStep ? Color.workBlue : Color.separator)
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                            .animation(PremiumAnimation.gentle, value: currentStep)
                    }
                }
            }
            .padding(.horizontal, PremiumSpacing.regular)
        }
        .padding(.vertical, PremiumSpacing.large)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PremiumCornerRadius.large))
    }
    
    private func stepColor(for step: Int) -> Color {
        if step < currentStep {
            return Color.workBlue
        } else if step == currentStep {
            return Color.workBlue
        } else {
            return .tertiarySystemBackground
        }
    }
    
    private func circleSize(for step: Int) -> CGFloat {
        step == currentStep ? 32 : 24
    }
    
    private func iconSize(for step: Int) -> CGFloat {
        step == currentStep ? 14 : 12
    }
    
    private func iconColor(for step: Int) -> Color {
        if step < currentStep {
            return .white
        } else if step == currentStep {
            return .white
        } else {
            return .tertiaryLabel
        }
    }
    
    @ViewBuilder
    private func stepIcon(for step: Int) -> some View {
        if step < currentStep {
            Image(systemName: "checkmark")
        } else {
            Text("\(step)")
                .font(.system(size: iconSize(for: step), weight: .bold, design: .rounded))
        }
    }
}

// MARK: - Extension pour utiliser les modifiers
extension View {
    func premiumCard(
        backgroundColor: Color = .systemBackground,
        cornerRadius: CGFloat = PremiumCornerRadius.medium,
        shadow: Shadow = PremiumShadow.soft
    ) -> some View {
        modifier(PremiumCard(backgroundColor: backgroundColor, cornerRadius: cornerRadius, shadow: shadow))
    }
    
    func premiumButton(
        style: PremiumButton.Style = .primary,
        size: PremiumButton.Size = .medium,
        isDisabled: Bool = false
    ) -> some View {
        modifier(PremiumButton(style: style, size: size, isDisabled: isDisabled))
    }
}

// MARK: - Premium Icons System
struct PremiumIcons {
    static let calendar = "calendar.badge.plus"
    static let days = "calendar.day.timeline.left"
    static let time = "clock.badge.checkmark"
    static let settings = "slider.horizontal.3"
    static let summary = "checkmark.seal.fill"
    static let close = "xmark"
    static let back = "chevron.left"
    static let forward = "chevron.right"
    static let confirm = "checkmark.circle.fill"
    static let split = "scissors"
    static let preset = "clock.badge.plus"
    static let gear = "gearshape.fill"
    static let plus = "plus.circle.fill"
}