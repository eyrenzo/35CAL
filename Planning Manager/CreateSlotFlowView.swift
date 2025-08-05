//
//  CreateSlotFlowView.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UIKit

// MARK: - Vue principale du workflow de création - PREMIUM REDESIGN
struct CreateSlotFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storageService = StorageService.shared
    
    @State private var currentStep = 1
    @State private var selectedWeekOffset: WeekOffset?
    @State private var selectedWeekdays: Set<Weekday> = []
    @State private var hasDifferentTimes = true
    @State private var startTime = Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date()
    @State private var endTime = Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date()
    @State private var secondStartTime = Calendar.current.date(from: DateComponents(hour: 14, minute: 0)) ?? Date()
    @State private var secondEndTime = Calendar.current.date(from: DateComponents(hour: 17, minute: 30)) ?? Date()
    @State private var individualTimes: [Weekday: (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)] = [:]
    @State private var createdSlotsCount = 0
    @State private var currentIndividualConfigIndex = 0
    
    private let totalSteps = 5
    private let stepTitles = [
        "Choisir la semaine",
        "Sélectionner les jours",
        "Type d'horaires",
        "Configurer les horaires",
        "Confirmer les créneaux"
    ]
    
    var body: some View {
        ZStack {
            // Background principal
            Color.systemGroupedBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. BARRE DE PROGRESSION FIXE - PREMIUM DESIGN
                PremiumProgressBar(
                    currentStep: currentStep,
                    totalSteps: totalSteps,
                    stepTitles: stepTitles
                )
                .zIndex(999) // Premier plan - toujours visible
                .background(.ultraThinMaterial)
                
                // 2. CONTENU PRINCIPAL - ANIMATIONS FLUIDES
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PremiumSpacing.large) {
                        currentStepView
                            .padding(.horizontal, PremiumSpacing.regular)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                            .animation(PremiumAnimation.spring, value: currentStep)
                    }
                    .padding(.top, PremiumSpacing.regular)
                    .padding(.bottom, PremiumSpacing.massive)
                }
                
                // 3. FOOTER DE NAVIGATION - DESIGN MODERNE
                if needsManualNext() || currentStep > 1 {
                    premiumNavigationFooter
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: PremiumCornerRadius.large))
                        .padding(.horizontal, PremiumSpacing.regular)
                        .padding(.bottom, PremiumSpacing.regular)
                        .zIndex(998)
                }
            }
        }
        .navigationBarHidden(true)
        .overlay(alignment: .topTrailing) {
            // Bouton fermer moderne
            Button(action: { dismiss() }) {
                Image(systemName: PremiumIcons.close)
                    .font(.title3)
                    .foregroundColor(.secondaryLabel)
                    .frame(width: 32, height: 32)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding(.top, 60)
            .padding(.trailing, PremiumSpacing.regular)
            .zIndex(1000)
        }
    }
    
    // MARK: - Premium Navigation Footer
    private var premiumNavigationFooter: some View {
        HStack(spacing: PremiumSpacing.medium) {
            // Bouton Précédent (si pas première étape)
            if currentStep > 1 {
                Button {
                    if currentStep == 4 && hasDifferentTimes && currentIndividualConfigIndex > 0 {
                        currentIndividualConfigIndex -= 1
                    } else {
                        goToPreviousStep()
                    }
                } label: {
                    HStack(spacing: PremiumSpacing.small) {
                        Image(systemName: PremiumIcons.back)
                        Text(currentStep == 4 && hasDifferentTimes && currentIndividualConfigIndex > 0 ? "Jour précédent" : "Précédent")
                    }
                }
                .premiumButton(style: .secondary, size: .large)
            }
            
            Spacer(minLength: 0)
            
            // Bouton Suivant/Confirmer
            if currentStep == 5 {
                // Étape finale : Confirmer
                Button {
                    createTimeSlots()
                } label: {
                    HStack(spacing: PremiumSpacing.small) {
                        Image(systemName: PremiumIcons.confirm)
                        Text("Confirmer")
                    }
                }
                .premiumButton(style: .success, size: .large)
            } else if currentStep == 4 && hasDifferentTimes {
                // Navigation jour suivant dans l'étape 4
                Button {
                    let sortedWeekdays = Array(selectedWeekdays).sorted { $0.rawValue < $1.rawValue }
                    let currentWeekday = sortedWeekdays[min(currentIndividualConfigIndex, sortedWeekdays.count - 1)]
                    
                    if let config = getCurrentIndividualConfig() {
                        individualTimes[currentWeekday] = config
                    }
                    
                    if currentIndividualConfigIndex < sortedWeekdays.count - 1 {
                        currentIndividualConfigIndex += 1
                    } else {
                        advanceToNextStep()
                    }
                } label: {
                    HStack(spacing: PremiumSpacing.small) {
                        Text(isLastIndividualDay ? "Terminer" : "Jour suivant")
                        Image(systemName: isLastIndividualDay ? PremiumIcons.confirm : PremiumIcons.forward)
                    }
                }
                .premiumButton(style: isLastIndividualDay ? .success : .primary, size: .large, isDisabled: !isCurrentIndividualConfigValid())
            } else if needsManualNext() {
                // Navigation normale
                Button(getNextButtonText()) {
                    advanceToNextStep()
                }
                .premiumButton(style: .primary, size: .large, isDisabled: !canAdvanceToNext())
            }
        }
        .padding(PremiumSpacing.regular)
    }
    

    
    // MARK: - Helpers pour navigation étape 4
    private var isLastIndividualDay: Bool {
        let sortedWeekdays = Array(selectedWeekdays).sorted { $0.rawValue < $1.rawValue }
        return currentIndividualConfigIndex >= sortedWeekdays.count - 1
    }
    
    private func getCurrentIndividualConfig() -> (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)? {
        return nil // Simplifié - la sauvegarde est gérée automatiquement
    }
    
    private func isCurrentIndividualConfigValid() -> Bool {
        return true // Validation gérée dans IndividualTimeConfigurationViewContent
    }
    

    
    // MARK: - Vue de l'étape actuelle - PREMIUM DESIGN
    @ViewBuilder
    private var currentStepView: some View {
        switch currentStep {
        case 1:
            PremiumWeekSelectionView(
                selectedWeekOffset: $selectedWeekOffset,
                onSelection: { advanceToNextStep() }
            )
            
        case 2:
            PremiumDaysSelectionView(
                weekOffset: selectedWeekOffset,
                selectedWeekdays: $selectedWeekdays,
                onSelection: { /* Manuel avec bouton Continuer */ }
            )
            
        case 3:
            PremiumTimeTypeSelectionView(
                hasDifferentTimes: $hasDifferentTimes,
                onSelection: { advanceToNextStep() }
            )
            
        case 4:
            if hasDifferentTimes {
                // Configuration individuelle premium
                PremiumIndividualTimeConfigView(
                    weekdays: Array(selectedWeekdays).sorted { $0.rawValue < $1.rawValue },
                    individualTimes: $individualTimes,
                    currentIndex: currentIndividualConfigIndex,
                    onSave: { weekday, times in
                        individualTimes[weekday] = times
                    }
                )
            } else {
                // Configuration unifiée premium
                PremiumUnifiedTimeConfigView(
                    startTime: $startTime,
                    endTime: $endTime,
                    secondStartTime: $secondStartTime,
                    secondEndTime: $secondEndTime,
                    onSelection: { advanceToNextStep() }
                )
            }
            
        case 5:
            PremiumSummaryView(
                selectedWeekdays: selectedWeekdays,
                weekOffset: selectedWeekOffset,
                individualTimes: individualTimes,
                hasDifferentTimes: hasDifferentTimes,
                uniformStartTime: startTime,
                uniformEndTime: endTime,
                uniformSecondStartTime: secondStartTime,
                uniformSecondEndTime: secondEndTime
            )
            
        default:
            EmptyView()
        }
    }
    

    
    // MARK: - Navigation Premium
    private func advanceToNextStep() {
        withAnimation(PremiumAnimation.spring) {
            if currentStep < totalSteps {
                // Intelligence: Skip étape 3 si un seul jour sélectionné
                if currentStep == 2 && selectedWeekdays.count == 1 {
                    hasDifferentTimes = false
                    currentStep = 4 // Skip directement à l'étape 4
                } else {
                    currentStep += 1
                }
            }
        }
        
        // Feedback haptique
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    private func goToPreviousStep() {
        withAnimation(PremiumAnimation.spring) {
            if currentStep > 1 {
                if currentStep == 4 && hasDifferentTimes && currentIndividualConfigIndex > 0 {
                    currentIndividualConfigIndex -= 1
                } else {
                    // Intelligence: Skip étape 3 en arrière si un seul jour
                    if currentStep == 4 && selectedWeekdays.count == 1 {
                        currentStep = 2 // Retour direct à l'étape 2
                    } else {
                        currentStep -= 1
                        if currentStep == 4 && hasDifferentTimes {
                            currentIndividualConfigIndex = max(0, Array(selectedWeekdays).count - 1)
                        }
                    }
                }
            }
        }
        
        // Feedback haptique
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    private func needsManualNext() -> Bool {
        switch currentStep {
        case 2: return true // Sélection multiple des jours
        case 3: return false // Pas de bouton Suivant, navigation par choix direct
        case 4: return !hasDifferentTimes // Configuration unifiée seulement
        default: return false
        }
    }
    
    private func canAdvanceToNext() -> Bool {
        switch currentStep {
        case 2: return !selectedWeekdays.isEmpty
        case 4: return !hasDifferentTimes // Pour la config unifiée
        default: return true
        }
    }
    
    private func getNextButtonText() -> String {
        switch currentStep {
        case 2: return "Continuer"
        case 4: return "Valider les horaires"
        default: return "Suivant"
        }
    }
    
    // MARK: - Création des créneaux
    private func createTimeSlots() {
        var newSlots: [TimeSlot] = []
        
        guard let weekOffset = selectedWeekOffset else { return }
        
        for weekday in selectedWeekdays {
            let times: (start: Date, end: Date, secondStart: Date?, secondEnd: Date?)
            
            if hasDifferentTimes {
                guard let individualTime = individualTimes[weekday] else { continue }
                times = individualTime
            } else {
                times = (
                    start: startTime,
                    end: endTime,
                    secondStart: (secondStartTime != Date() && secondEndTime != Date()) ? secondStartTime : nil,
                    secondEnd: (secondStartTime != Date() && secondEndTime != Date()) ? secondEndTime : nil
                )
            }
            
            let slot = TimeSlot(
                weekOffset: weekOffset,
                weekday: weekday,
                startTime: times.start,
                endTime: times.end,
                secondStartTime: times.secondStart,
                secondEndTime: times.secondEnd
            )
            
            newSlots.append(slot)
        }
        
        // Ajouter les créneaux au storage
        for slot in newSlots {
            storageService.addPendingTimeSlot(slot)
        }
        
        createdSlotsCount = newSlots.count
        
        // Fermer la vue après un délai
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
    }
