//
//  PremiumTimeConfigViews.swift
//  Planning Manager
//
//  Vues premium pour la configuration des horaires
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UIKit

// MARK: - Premium Unified Time Config View
struct PremiumUnifiedTimeConfigView: View {
    @Binding var startTime: Date
    @Binding var endTime: Date
    @Binding var secondStartTime: Date
    @Binding var secondEndTime: Date
    let onSelection: () -> Void
    
    @State private var isSplit = false
    @State private var showPresets = false
    @StateObject private var storageService = StorageService.shared
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.settings)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.workBlue)
                    .symbolEffect(.variableColor, value: isSplit)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Définir les horaires")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    Text("Configuration pour tous les jours sélectionnés")
                        .font(.bodyText)
                        .foregroundColor(.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Mode Buttons
            HStack(spacing: PremiumSpacing.medium) {
                PremiumModeButton(
                    title: "Créneau coupé",
                    icon: PremiumIcons.split,
                    isSelected: isSplit,
                    color: Color.splitPurple
                ) {
                    withAnimation(PremiumAnimation.spring) {
                        isSplit.toggle()
                        if isSplit && showPresets {
                            showPresets = false
                        }
                    }
                }
                
                PremiumModeButton(
                    title: "Presets",
                    icon: PremiumIcons.preset,
                    isSelected: showPresets,
                    color: Color.premiumTeal
                ) {
                    withAnimation(PremiumAnimation.spring) {
                        showPresets.toggle()
                        if showPresets && isSplit {
                            isSplit = false
                        }
                    }
                }
            }
            
            // Content
            if showPresets {
                PremiumPresetsGrid(
                    presets: storageService.getAllPresets(),
                    onPresetSelected: { preset in
                        applyPreset(preset)
                        showPresets = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            onSelection()
                        }
                    }
                )
            } else {
                VStack(spacing: PremiumSpacing.large) {
                    // Premier créneau
                    PremiumTimeRangeCard(
                        title: isSplit ? "Premier créneau" : "Horaires de travail",
                        startTime: $startTime,
                        endTime: $endTime,
                        color: Color.workBlue
                    )
                    
                    // Deuxième créneau si coupé
                    if isSplit {
                        PremiumTimeRangeCard(
                            title: "Deuxième créneau",
                            startTime: $secondStartTime,
                            endTime: $secondEndTime,
                            color: Color.splitPurple
                        )
                    }
                    
                    // Validation
                    if let error = validationMessage {
                        PremiumErrorCard(message: error)
                    }
                }
            }
        }
        .padding(.vertical, PremiumSpacing.large)
    }
    
    private var validationMessage: String? {
        if endTime <= startTime {
            return "L'heure de fin doit être après l'heure de début"
        }
        
        if isSplit {
            if secondEndTime <= secondStartTime {
                return "L'heure de fin du 2ème créneau doit être après l'heure de début"
            }
            if secondStartTime <= endTime {
                return "Le 2ème créneau doit commencer après la fin du 1er"
            }
        }
        
        return nil
    }
    
    private func applyPreset(_ preset: WorkPreset) {
        startTime = preset.startTime
        endTime = preset.endTime
        
        if preset.isSplit {
            isSplit = true
            secondStartTime = preset.secondStartTime ?? Date()
            secondEndTime = preset.secondEndTime ?? Date()
        } else {
            isSplit = false
        }
        
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
}

// MARK: - Premium Individual Time Config View
struct PremiumIndividualTimeConfigView: View {
    let weekdays: [Weekday]
    @Binding var individualTimes: [Weekday: (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)]
    let currentIndex: Int
    let onSave: (Weekday, (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)) -> Void
    
    @State private var startTime = Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date()
    @State private var endTime = Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date()
    @State private var secondStartTime = Calendar.current.date(from: DateComponents(hour: 14, minute: 0)) ?? Date()
    @State private var secondEndTime = Calendar.current.date(from: DateComponents(hour: 17, minute: 30)) ?? Date()
    @State private var isSplit = false
    
    private var currentWeekday: Weekday {
        let sortedWeekdays = weekdays.sorted { $0.rawValue < $1.rawValue }
        return sortedWeekdays[min(currentIndex, sortedWeekdays.count - 1)]
    }
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section avec indicateur de progression
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.days)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.workBlue)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Configuration \(currentWeekday.displayName)")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    HStack(spacing: PremiumSpacing.small) {
                        Text("\(currentIndex + 1) / \(weekdays.count)")
                            .font(.bodyText)
                            .foregroundColor(.secondaryLabel)
                        
                        if isSplit {
                            Text("•")
                                .foregroundColor(.secondaryLabel)
                            
                            Text("Créneau coupé")
                                .font(.captionText)
                                .foregroundColor(Color.splitPurple)
                                .fontWeight(.semibold)
                                .padding(.horizontal, PremiumSpacing.small)
                                .padding(.vertical, PremiumSpacing.tiny)
                                .background(Color.splitPurple.opacity(0.1), in: Capsule())
                        }
                    }
                }
            }
            
            // Mode Split
            PremiumModeButton(
                title: "Créneau coupé",
                icon: PremiumIcons.split,
                isSelected: isSplit,
                color: Color.splitPurple
            ) {
                withAnimation(PremiumAnimation.spring) {
                    isSplit.toggle()
                }
            }
            
            // Time Configuration
            VStack(spacing: PremiumSpacing.large) {
                // Premier créneau
                PremiumTimeRangeCard(
                    title: isSplit ? "Premier créneau" : "Horaires",
                    startTime: $startTime,
                    endTime: $endTime,
                    color: Color.workBlue
                )
                
                // Deuxième créneau si coupé
                if isSplit {
                    PremiumTimeRangeCard(
                        title: "Deuxième créneau",
                        startTime: $secondStartTime,
                        endTime: $secondEndTime,
                        color: Color.splitPurple
                    )
                }
                
                // Validation
                if let error = validationMessage {
                    PremiumErrorCard(message: error)
                }
            }
        }
        .padding(.vertical, PremiumSpacing.large)
        .onAppear {
            loadExistingConfiguration()
        }
        .onChange(of: currentIndex) { _ in
            loadExistingConfiguration()
        }
        .onChange(of: startTime) { _ in saveCurrentConfiguration() }
        .onChange(of: endTime) { _ in saveCurrentConfiguration() }
        .onChange(of: secondStartTime) { _ in saveCurrentConfiguration() }
        .onChange(of: secondEndTime) { _ in saveCurrentConfiguration() }
        .onChange(of: isSplit) { _ in saveCurrentConfiguration() }
    }
    
    private var validationMessage: String? {
        if endTime <= startTime {
            return "L'heure de fin doit être après l'heure de début"
        }
        
        if isSplit {
            if secondEndTime <= secondStartTime {
                return "L'heure de fin du 2ème créneau doit être après l'heure de début"
            }
            if secondStartTime <= endTime {
                return "Le 2ème créneau doit commencer après la fin du 1er"
            }
        }
        
        return nil
    }
    
    private func loadExistingConfiguration() {
        if let existing = individualTimes[currentWeekday] {
            startTime = existing.start
            endTime = existing.end
            if let secondStart = existing.secondStart, let secondEnd = existing.secondEnd {
                secondStartTime = secondStart
                secondEndTime = secondEnd
                isSplit = true
            } else {
                isSplit = false
            }
        }
    }
    
    private func saveCurrentConfiguration() {
        let config = (
            start: startTime,
            end: endTime,
            secondStart: isSplit ? secondStartTime : nil,
            secondEnd: isSplit ? secondEndTime : nil
        )
        onSave(currentWeekday, config)
    }
}

// MARK: - Premium Summary View
struct PremiumSummaryView: View {
    let selectedWeekdays: Set<Weekday>
    let weekOffset: WeekOffset?
    let individualTimes: [Weekday: (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)]
    let hasDifferentTimes: Bool
    let uniformStartTime: Date
    let uniformEndTime: Date
    let uniformSecondStartTime: Date?
    let uniformSecondEndTime: Date?
    
    var body: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Hero Section
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: PremiumIcons.summary)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundColor(Color.successGreen)
                    .symbolEffect(.bounce.down, value: selectedWeekdays.count)
                
                VStack(spacing: PremiumSpacing.small) {
                    Text("Récapitulatif")
                        .font(.heroTitle)
                        .foregroundColor(.label)
                    
                    Text("Vérifiez vos \(selectedWeekdays.count) créneau\(selectedWeekdays.count > 1 ? "x" : "") avant de les créer")
                        .font(.bodyText)
                        .foregroundColor(.secondaryLabel)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Slots List
            VStack(spacing: PremiumSpacing.medium) {
                ForEach(Array(selectedWeekdays).sorted { $0.rawValue < $1.rawValue }, id: \.self) { weekday in
                    if let times = getTimes(for: weekday) {
                        PremiumSlotCard(
                            weekday: weekday,
                            weekOffset: weekOffset,
                            times: times
                        )
                    }
                }
            }
            
            // Success Message
            VStack(spacing: PremiumSpacing.small) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(Color.successGreen)
                
                Text("Prêt à confirmer vos créneaux")
                    .font(.bodyText)
                    .foregroundColor(Color.successGreen)
                    .fontWeight(.medium)
            }
            .padding(PremiumSpacing.medium)
            .background(Color.successGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: PremiumCornerRadius.medium))
        }
        .padding(.vertical, PremiumSpacing.large)
    }
    
    private func getTimes(for weekday: Weekday) -> (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)? {
        if hasDifferentTimes {
            return individualTimes[weekday]
        } else {
            return (
                start: uniformStartTime,
                end: uniformEndTime,
                secondStart: uniformSecondStartTime,
                secondEnd: uniformSecondEndTime
            )
        }
    }
}

// MARK: - Premium Components

// Mode Button
private struct PremiumModeButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            HStack(spacing: PremiumSpacing.small) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : icon)
                    .font(.bodyText)
                    .foregroundColor(isSelected ? .white : color)
                
                Text(title)
                    .font(.bodyText)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .white : color)
            }
            .padding(.horizontal, PremiumSpacing.medium)
            .padding(.vertical, PremiumSpacing.small)
            .background(
                RoundedRectangle(cornerRadius: PremiumCornerRadius.medium)
                    .fill(isSelected ? color : color.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: PremiumCornerRadius.medium)
                    .stroke(color, lineWidth: isSelected ? 0 : 1)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(PremiumAnimation.spring, value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Time Range Card
private struct PremiumTimeRangeCard: View {
    let title: String
    @Binding var startTime: Date
    @Binding var endTime: Date
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: PremiumSpacing.medium) {
            Text(title)
                .font(.cardTitle)
                .foregroundColor(color)
                .fontWeight(.semibold)
            
            VStack(spacing: PremiumSpacing.small) {
                PremiumTimeRow(title: "Début", time: $startTime, icon: "clock")
                PremiumTimeRow(title: "Fin", time: $endTime, icon: "clock.fill")
            }
        }
        .padding(PremiumSpacing.regular)
        .premiumCard(
            backgroundColor: color.opacity(0.05),
            shadow: PremiumShadow.soft
        )
    }
}

// Time Row
private struct PremiumTimeRow: View {
    let title: String
    @Binding var time: Date
    let icon: String
    
    var body: some View {
        HStack {
            Label {
                Text(title)
                    .font(.bodyText)
                    .fontWeight(.medium)
            } icon: {
                Image(systemName: icon)
                    .foregroundColor(Color.workBlue)
            }
            
            Spacer()
            
            PremiumTimePicker(time: $time)
        }
        .padding(PremiumSpacing.small)
        .background(Color.systemBackground, in: RoundedRectangle(cornerRadius: PremiumCornerRadius.small))
    }
}

// Time Picker
private struct PremiumTimePicker: View {
    @Binding var time: Date
    
    @State private var selectedHour: Int = 6
    @State private var selectedMinute: Int = 0
    
    private let hours = Array(0...23)
    private let minutes = [0, 10, 20, 30, 40, 50]
    
    var body: some View {
        HStack(spacing: PremiumSpacing.tiny) {
            // Heures
            Picker("Heure", selection: $selectedHour) {
                ForEach(hours, id: \.self) { hour in
                    Text(String(format: "%02d", hour))
                        .tag(hour)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 60, height: 80)
            .clipped()
            
            Text("h")
                .font(.bodyText)
                .foregroundColor(.secondaryLabel)
            
            // Minutes
            Picker("Minutes", selection: $selectedMinute) {
                ForEach(minutes, id: \.self) { minute in
                    Text(String(format: "%02d", minute))
                        .tag(minute)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 60, height: 80)
            .clipped()
        }
        .onAppear {
            updatePickersFromDate()
        }
        .onChange(of: selectedHour) {
            updateTimeFromPickers()
        }
        .onChange(of: selectedMinute) {
            updateTimeFromPickers()
        }
        .onChange(of: time) {
            updatePickersFromDate()
        }
    }
    
    private func updatePickersFromDate() {
        let calendar = Calendar.current
        selectedHour = calendar.component(.hour, from: time)
        let currentMinute = calendar.component(.minute, from: time)
        selectedMinute = (currentMinute / 10) * 10
    }
    
    private func updateTimeFromPickers() {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: time)
        components.hour = selectedHour
        components.minute = selectedMinute
        if let newTime = calendar.date(from: components) {
            time = newTime
        }
    }
}

// Presets Grid
private struct PremiumPresetsGrid: View {
    let presets: [WorkPreset]
    let onPresetSelected: (WorkPreset) -> Void
    
    var body: some View {
        if presets.isEmpty {
            VStack(spacing: PremiumSpacing.medium) {
                Image(systemName: "clock.badge.exclamationmark")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(.secondaryLabel)
                
                Text("Aucun preset disponible")
                    .font(.bodyText)
                    .foregroundColor(.secondaryLabel)
                
                Text("Créez vos presets dans les paramètres")
                    .font(.captionText)
                    .foregroundColor(.tertiaryLabel)
            }
            .padding(PremiumSpacing.extraLarge)
            .premiumCard()
        } else {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: PremiumSpacing.medium) {
                ForEach(presets, id: \.id) { preset in
                    PremiumPresetCard(preset: preset) {
                        onPresetSelected(preset)
                    }
                }
            }
        }
    }
}

// Preset Card
private struct PremiumPresetCard: View {
    let preset: WorkPreset
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            VStack(spacing: PremiumSpacing.small) {
                // Header
                VStack(spacing: PremiumSpacing.tiny) {
                    Image(systemName: preset.isSplit ? PremiumIcons.split : "clock")
                        .font(.title2)
                        .foregroundColor(preset.isSplit ? Color.splitPurple : Color.workBlue)
                    
                    Text(preset.name)
                        .font(.captionText)
                        .fontWeight(.semibold)
                        .foregroundColor(.label)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
                
                Divider()
                
                // Times
                VStack(spacing: PremiumSpacing.tiny) {
                    if preset.isSplit {
                        VStack(spacing: PremiumSpacing.tiny) {
                            Text(formatTimeRange(preset.startTime, preset.endTime))
                                .font(.caption2)
                                .foregroundColor(.label)
                            
                            if let secondStart = preset.secondStartTime, let secondEnd = preset.secondEndTime {
                                Text(formatTimeRange(secondStart, secondEnd))
                                    .font(.caption2)
                                    .foregroundColor(Color.splitPurple)
                            }
                        }
                    } else {
                        Text(formatTimeRange(preset.startTime, preset.endTime))
                            .font(.captionText)
                            .foregroundColor(.label)
                    }
                }
            }
            .padding(PremiumSpacing.small)
            .premiumCard(
                backgroundColor: preset.isSplit ? Color.splitPurple.opacity(0.05) : Color.workBlue.opacity(0.05),
                shadow: PremiumShadow.soft
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatTimeRange(_ start: Date, _ end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }
}

// Slot Card
private struct PremiumSlotCard: View {
    let weekday: Weekday
    let weekOffset: WeekOffset?
    let times: (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
    
    var body: some View {
        HStack(spacing: PremiumSpacing.medium) {
            // Day Info
            VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                Text(weekday.displayName)
                    .font(.cardTitle)
                    .foregroundColor(.label)
                
                if let weekOffset = weekOffset {
                    Text(weekOffset.displayName)
                        .font(.captionText)
                        .foregroundColor(.secondaryLabel)
                }
            }
            
            Spacer()
            
            // Time Info
            VStack(alignment: .trailing, spacing: PremiumSpacing.tiny) {
                Text(timeFormatter.string(from: times.start) + " - " + timeFormatter.string(from: times.end))
                    .font(.bodyText)
                    .fontWeight(.medium)
                    .foregroundColor(.label)
                
                if let secondStart = times.secondStart, let secondEnd = times.secondEnd {
                    Text(timeFormatter.string(from: secondStart) + " - " + timeFormatter.string(from: secondEnd))
                        .font(.bodyText)
                        .fontWeight(.medium)
                        .foregroundColor(Color.splitPurple)
                    
                    Text("Coupé")
                        .font(.caption2)
                        .foregroundColor(Color.splitPurple)
                        .fontWeight(.semibold)
                        .padding(.horizontal, PremiumSpacing.small)
                        .padding(.vertical, PremiumSpacing.tiny)
                        .background(Color.splitPurple.opacity(0.1), in: Capsule())
                }
            }
        }
        .padding(PremiumSpacing.regular)
        .premiumCard(shadow: PremiumShadow.soft)
    }
}

// Error Card
private struct PremiumErrorCard: View {
    let message: String
    
    var body: some View {
        HStack(spacing: PremiumSpacing.small) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color.errorRed)
            
            Text(message)
                .font(.captionText)
                .foregroundColor(Color.errorRed)
                .multilineTextAlignment(.leading)
        }
        .padding(PremiumSpacing.medium)
        .background(Color.errorRed.opacity(0.1), in: RoundedRectangle(cornerRadius: PremiumCornerRadius.small))
    }
}
