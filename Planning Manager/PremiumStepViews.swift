//
//  PremiumStepViews.swift
//  Planning Manager
//
//  Vues premium pour chaque étape du workflow
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UIKit

// MARK: - Premium Week Selection View
struct PremiumWeekSelectionView: View {
    @Binding var selectedWeekOffset: WeekOffset?
    let onSelection: () -> Void
    
    private let weekOptions: [WeekOffset] = [.current, .plusOne, .plusTwo]
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.calendar)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.workBlue)
                    .symbolEffect(.bounce, value: selectedWeekOffset)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Quelle semaine ?")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    Text("Sélectionnez la semaine pour vos nouveaux créneaux")
                        .font(.bodyText)
                        .foregroundColor(.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Week Options
            VStack(spacing: PremiumSpacing.medium) {
                ForEach(weekOptions, id: \.self) { weekOffset in
                    PremiumWeekCard(
                        weekOffset: weekOffset,
                        isSelected: selectedWeekOffset == weekOffset
                    ) {
                        selectedWeekOffset = weekOffset
                        
                        // Auto-advance avec délai
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSelection()
                        }
                    }
                }
            }
        }
        .padding(.vertical, PremiumSpacing.large)
    }
}

// MARK: - Premium Week Card
private struct PremiumWeekCard: View {
    let weekOffset: WeekOffset
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            HStack(spacing: PremiumSpacing.medium) {
                // Icône
                Circle()
                    .fill(isSelected ? Color.workBlue : Color.tertiarySystemBackground)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: weekOffset == .current ? "calendar.circle" : "calendar.badge.plus")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(isSelected ? .white : .secondaryLabel)
                    )
                
                // Contenu
                VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                    Text(weekOffset.displayName)
                        .font(.cardTitle)
                        .foregroundColor(.label)
                    
                    Text(weekOffset.dateRange)
                        .font(.captionText)
                        .foregroundColor(.secondaryLabel)
                }
                
                Spacer()
                
                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color.workBlue)
                }
            }
            .padding(PremiumSpacing.regular)
            .premiumCard(
                backgroundColor: isSelected ? Color.workBlue.opacity(0.05) : Color.systemBackground,
                shadow: isSelected ? PremiumShadow.medium : PremiumShadow.soft
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(PremiumAnimation.spring, value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Premium Days Selection View
struct PremiumDaysSelectionView: View {
    let weekOffset: WeekOffset?
    @Binding var selectedWeekdays: Set<Weekday>
    let onSelection: () -> Void
    
    private let weekdays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.days)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.workBlue)
                    .symbolEffect(.pulse, value: selectedWeekdays.count)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Quels jours ?")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    Text("Sélectionnez un ou plusieurs jours de travail")
                        .font(.bodyText)
                        .foregroundColor(.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Days Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: PremiumSpacing.medium) {
                ForEach(weekdays, id: \.self) { weekday in
                    PremiumDayButton(
                        weekday: weekday,
                        weekOffset: weekOffset,
                        isSelected: selectedWeekdays.contains(weekday)
                    ) {
                        if selectedWeekdays.contains(weekday) {
                            selectedWeekdays.remove(weekday)
                        } else {
                            selectedWeekdays.insert(weekday)
                        }
                        
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                    }
                }
            }
            
            // Selection Counter
            if !selectedWeekdays.isEmpty {
                Text("\(selectedWeekdays.count) jour\(selectedWeekdays.count > 1 ? "s" : "") sélectionné\(selectedWeekdays.count > 1 ? "s" : "")")
                    .font(.captionText)
                    .foregroundColor(Color.workBlue)
                    .padding(.horizontal, PremiumSpacing.medium)
                    .padding(.vertical, PremiumSpacing.small)
                    .background(Color.workBlue.opacity(0.1), in: Capsule())
            }
        }
        .padding(.vertical, PremiumSpacing.large)
    }
}

// MARK: - Premium Day Button
private struct PremiumDayButton: View {
    let weekday: Weekday
    let weekOffset: WeekOffset?
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: PremiumSpacing.small) {
                // Day Label
                Text(weekday.shortName)
                    .font(.cardTitle)
                    .foregroundColor(isSelected ? .white : .label)
                
                // Date
                if let date = weekOffset?.dateFor(weekday: weekday) {
                    Text(DateFormatter.dayNumber.string(from: date))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : .label)
                }
            }
            .frame(height: 80)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: PremiumCornerRadius.medium)
                    .fill(isSelected ? Color.workBlue : Color.tertiarySystemBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: PremiumCornerRadius.medium)
                    .stroke(isSelected ? Color.workBlue : Color.separator, lineWidth: isSelected ? 2 : 1)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(PremiumAnimation.spring, value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Premium Time Type Selection View
struct PremiumTimeTypeSelectionView: View {
    @Binding var hasDifferentTimes: Bool
    let onSelection: () -> Void
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.time)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.workBlue)
                    .symbolEffect(.variableColor, value: hasDifferentTimes)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Type d'horaires")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    Text("Les horaires seront-ils identiques ou différents ?")
                        .font(.bodyText)
                        .foregroundColor(.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Options
            VStack(spacing: PremiumSpacing.medium) {
                PremiumTimeTypeOption(
                    title: "Horaires identiques",
                    subtitle: "Mêmes heures pour tous les jours",
                    icon: "clock.circle",
                    isSelected: !hasDifferentTimes
                ) {
                    hasDifferentTimes = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onSelection()
                    }
                }
                
                PremiumTimeTypeOption(
                    title: "Horaires différents",
                    subtitle: "Configurer chaque jour individuellement",
                    icon: "clock.badge.questionmark",
                    isSelected: hasDifferentTimes
                ) {
                    hasDifferentTimes = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onSelection()
                    }
                }
            }
        }
        .padding(.vertical, PremiumSpacing.large)
    }
}

// MARK: - Premium Time Type Option
private struct PremiumTimeTypeOption: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            HStack(spacing: PremiumSpacing.medium) {
                // Icon
                Circle()
                    .fill(isSelected ? Color.workBlue : Color.tertiarySystemBackground)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(isSelected ? .white : .secondaryLabel)
                    )
                
                // Content
                VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                    Text(title)
                        .font(.cardTitle)
                        .foregroundColor(.label)
                    
                    Text(subtitle)
                        .font(.captionText)
                        .foregroundColor(.secondaryLabel)
                }
                
                Spacer()
                
                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color.workBlue)
                }
            }
            .padding(PremiumSpacing.regular)
            .premiumCard(
                backgroundColor: isSelected ? Color.workBlue.opacity(0.05) : Color.systemBackground,
                shadow: isSelected ? PremiumShadow.medium : PremiumShadow.soft
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(PremiumAnimation.spring, value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Extensions pour les dates
extension DateFormatter {
    static let dayNumber: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter
    }()
}

extension WeekOffset {
    func getStartOfWeek() -> Date {
        let calendar = Calendar.current
        let today = Date()
        let weekInterval = calendar.dateInterval(of: .weekOfYear, for: today)!
        let startOfCurrentWeek = weekInterval.start
        
        // Ajuster pour obtenir le lundi comme premier jour
        let componentsToMonday = calendar.dateComponents([.weekday], from: startOfCurrentWeek)
        let daysFromMonday = (componentsToMonday.weekday! - 2 + 7) % 7
        let mondayOfCurrentWeek = calendar.date(byAdding: .day, value: -daysFromMonday, to: startOfCurrentWeek)!
        
        return calendar.date(byAdding: .weekOfYear, value: self.rawValue, to: mondayOfCurrentWeek) ?? mondayOfCurrentWeek
    }
    
    var dateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        
        let startDate = getStartOfWeek()
        let endDate = Calendar.current.date(byAdding: .day, value: 6, to: startDate) ?? startDate
        
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
    
    func dateFor(weekday: Weekday) -> Date? {
        let calendar = Calendar.current
        let startOfWeek = self.getStartOfWeek()
        let dayOffset = weekday.rawValue - 1 // Lundi = 0
        return calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek)
    }
}

