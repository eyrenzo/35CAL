//
//  ContentView.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var storageService = StorageService.shared
    @StateObject private var calendarService = CalendarService.shared
    @StateObject private var notificationService = NotificationService.shared
    
    @State private var showingNewSlotView = false
    @State private var showingPresetsView = false
    @State private var showingSettingsView = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var servicesInitialized = false
    
    var body: some View {
        NavigationView {
            if servicesInitialized {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: PremiumSpacing.large) {
                        // Header premium avec gradient mesh
                        premiumHeaderView
                            .padding(.top, PremiumSpacing.massive)
                        
                        // Informations du planning
                        premiumPlanningInfoView
                        
                        // Boutons principaux avec design moderne
                        premiumMainButtonsView
                        
                        // Liste des créneaux en attente
                        premiumPendingSlotsView
                        
                        // Message d'aide pour les permissions calendrier
                        premiumCalendarHelpView
                    }
                    .padding(.horizontal, PremiumSpacing.regular)
                    .padding(.bottom, PremiumSpacing.massive)
                }
                .background(Color.systemGroupedBackground)
                .navigationBarHidden(true)
                .overlay(alignment: .topTrailing) {
                    // Bouton paramètres moderne
                    Button(action: {
                        showingSettingsView = true
                    }) {
                        Image(systemName: PremiumIcons.gear)
                            .font(.title3)
                            .foregroundColor(.secondaryLabel)
                            .frame(width: 32, height: 32)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(.top, 60)
                    .padding(.trailing, PremiumSpacing.regular)
                }
            } else {
                // Écran de chargement premium
                VStack(spacing: PremiumSpacing.large) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: Color.workBlue))
                    
                    VStack(spacing: PremiumSpacing.small) {
                        Text("Planning Manager")
                            .font(.heroTitle)
                            .foregroundColor(.label)
                        
                        Text("Initialisation en cours...")
                            .font(.bodyText)
                            .foregroundColor(.secondaryLabel)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.systemGroupedBackground)
                .navigationBarHidden(true)
            }
        }
        .sheet(isPresented: $showingNewSlotView) {
            CreateSlotFlowView()
        }
        .sheet(isPresented: $showingPresetsView) {
            PresetsView()
        }
        .sheet(isPresented: $showingSettingsView) {
            SettingsView()
        }
        .alert("Planning Manager", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            if !servicesInitialized {
                setupServices()
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Mois actuel avec mesh personnalisable
            HStack {
                Text(currentMonthText())
                    .font(.system(size: 42, weight: .black, design: .default)) // SF Pro
                    .foregroundStyle(currentThemeMesh)
                    .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 2)
                
                Spacer()
            }
            
            HStack(spacing: 8) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
                
                Text("Planning")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
    
    private var currentThemeMesh: LinearGradient {
        let theme = storageService.getSelectedTheme()
        return LinearGradient(
            colors: theme.colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // MARK: - Planning Info View
    private var planningInfoView: some View {
        VStack(spacing: 10) {
            // Status du planning unifié
            HStack {
                Image(systemName: "clock.badge.checkmark")
                    .foregroundColor(.green)
                
                if storageService.getPendingTimeSlots().isEmpty {
                    Text("Aucun créneau en attente")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    Text("Planning mis à jour jusqu'au \(formatPlanningDate())")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Bouton autorisations simplifié
                if !calendarService.isAuthorized || !notificationService.isAuthorized {
                    Button(action: {
                        showingSettingsView = true
                    }) {
                        Image(systemName: "gear")
                            .foregroundColor(.orange)
                    }
                }
            }
        }
    }
    
    // MARK: - Main Buttons View
    private var mainButtonsView: some View {
        VStack(spacing: 15) {
            // Bouton Nouveau créneau
            Button(action: {
                    if isCalendarSelected() {
                        showingNewSlotView = true
                    } else {
                        showCalendarSelectionAlert()
                    }
                }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                    Text("Nouveau créneau")
                        .font(.headline)
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            // Boutons secondaires
            HStack(spacing: 10) {
                Button(action: {
                    showingPresetsView = true
                }) {
                    HStack {
                        Image(systemName: "bookmark.fill")
                        Text("Presets")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray5))
                    .foregroundColor(.primary)
                    .cornerRadius(10)
                }
                
                Button(action: {
                    if isCalendarSelected() {
                        Task {
                            await saveToCalendar()
                        }
                    } else {
                        showCalendarSelectionAlert()
                    }
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "calendar.badge.plus")
                        }
                        Text("Enregistrer")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(storageService.getPendingTimeSlots().isEmpty ? Color(.systemGray5) : Color.green)
                    .foregroundColor(storageService.getPendingTimeSlots().isEmpty ? .secondary : .white)
                    .cornerRadius(10)
                }
                .disabled(storageService.getPendingTimeSlots().isEmpty || isLoading)
            }
        }
    }
    
    // MARK: - Pending Slots View
    private var pendingSlotsView: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !storageService.getPendingTimeSlots().isEmpty {
                HStack {
                    Text("Créneaux en attente")
                        .font(.headline)
                    Spacer()
                    Text("\(storageService.getPendingTimeSlots().count)")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(storageService.getPendingTimeSlots()) { slot in
                            TimeSlotRowView(timeSlot: slot, onDelete: {
                                storageService.removePendingTimeSlot(slot)
                            })
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
        }
    }
    
    // MARK: - Calendar Permission Help View
    private var calendarPermissionHelpView: some View {
        Group {
            if calendarService.authorizationStatus == .denied {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Accès au calendrier refusé")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("Pour sauvegarder vos créneaux, autorisez l'accès dans les Réglages")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    Button(action: {
                        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settingsUrl)
                        }
                    }) {
                        HStack {
                            Image(systemName: "gear")
                            Text("Ouvrir les Réglages")
                        }
                        .font(.caption)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            } else if calendarService.authorizationStatus == .notDetermined && !storageService.getPendingTimeSlots().isEmpty {
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title3)
                        
                        Text("Autorisez l'accès au calendrier pour sauvegarder vos créneaux")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
        }
        .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    

    
    // MARK: - Helper Methods
    private func currentMonthText() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: Date()).capitalized
    }
    
    private func isCalendarSelected() -> Bool {
        return storageService.getSelectedCalendarId() != nil
    }
    
    private func showCalendarSelectionAlert() {
        alertMessage = "Veuillez d'abord sélectionner un calendrier dans les Paramètres avant de créer des événements."
        showingAlert = true
    }
    
    // MARK: - Methods
    private func setupServices() {
        Task {
            // Initialisation progressive et sécurisée
            await MainActor.run {
                // Vérifier les statuts actuels
                calendarService.checkAuthorizationStatus()
                notificationService.checkAuthorizationStatus()
            }
            
            // Marquer comme initialisé d'abord pour afficher l'interface
            await MainActor.run {
                servicesInitialized = true
            }
            
            // Demander les permissions si nécessaire (avec délai pour laisser l'interface se charger)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                Task {
                    await requestPermissionsIfNeeded()
                }
            }
            
            // Configuration différée des notifications
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                notificationService.setupNotificationCategories()
            }
        }
    }
    
    private func requestPermissionsIfNeeded() async {
        // Demander les permissions calendrier si pas encore accordées
        if !calendarService.isAuthorized {
            let calendarGranted = await calendarService.requestCalendarAccess()
            
            if !calendarGranted {
                // Afficher une alerte à l'utilisateur
                await MainActor.run {
                    self.alertMessage = """
                    ⚠️ Accès au calendrier requis
                    
                    Pour utiliser Planning Manager, vous devez autoriser l'accès à vos calendriers.
                    
                    1. Allez dans Réglages > Confidentialité > Calendriers
                    2. Activez Planning Manager
                    3. Redémarrez l'application
                    """
                    self.showingAlert = true
                }
            }
        }
        
        // Demander les permissions notifications si pas encore accordées
        if !notificationService.isAuthorized {
            let notificationGranted = await notificationService.requestNotificationPermission()
            if !notificationGranted {
                // Accès aux notifications refusé
            }
        }
        
        // Programmer le rappel du lundi si autorisé
        if notificationService.isAuthorized {
            let mondayScheduled = await notificationService.scheduleMondayReminder()
            if !mondayScheduled {
                // Impossible de programmer le rappel du lundi
            }
        }
    }
    
    private func saveToCalendar() async {
        guard !storageService.getPendingTimeSlots().isEmpty else { return }
        
        isLoading = true
        
        if !calendarService.isAuthorized {
            let authorized = await calendarService.requestCalendarAccess()
            if !authorized {
                alertMessage = "L'accès au calendrier est requis pour enregistrer vos créneaux."
                showingAlert = true
                isLoading = false
                return
            }
        }
        
        let timeSlots = storageService.getPendingTimeSlots()
        
        // Vérifier les conflits avec les événements existants
        let conflicts = await calendarService.checkExistingConflicts(for: timeSlots)
        
        if !conflicts.isEmpty {
            var conflictMessage = "⚠️ Conflits détectés:\n\n"
            for (slot, message) in conflicts.prefix(3) { // Limiter à 3 conflits pour l'affichage
                let dayFormatter = DateFormatter()
                dayFormatter.dateFormat = "EEEE dd/MM"
                dayFormatter.locale = Locale(identifier: "fr_FR")
                
                conflictMessage += "• \(dayFormatter.string(from: slot.actualDate))\n\(message)\n\n"
            }
            
            if conflicts.count > 3 {
                conflictMessage += "... et \(conflicts.count - 3) autre(s) conflit(s)"
            }
            
            conflictMessage += "\nVoulez-vous continuer l'enregistrement ?"
            
            // Afficher l'alerte de conflit et attendre la réponse de l'utilisateur
            await showConflictAlert(message: conflictMessage, timeSlots: timeSlots)
            return
        }
        
        // Aucun conflit, procéder à l'enregistrement
        await performSaveToCalendar(timeSlots: timeSlots)
    }
    
    private func performSaveToCalendar(timeSlots: [TimeSlot]) async {
        let result = await calendarService.addMultipleTimeSlotsToCalendar(timeSlots)
        
        switch result {
        case .success(let count):
            // Programmer les notifications pour ces créneaux
            if notificationService.isAuthorized {
                let remindersScheduled = await notificationService.scheduleWorkReminders(for: timeSlots)
                if remindersScheduled == 0 {
                    // Impossible de programmer les rappels de travail
                }
            }
            
            // Mettre à jour la date de mise à jour
            storageService.updateLastUpdateDate(Date())
            
            // Vider la liste des créneaux en attente
            storageService.clearPendingTimeSlots()
            
            alertMessage = "\(count) créneau(x) enregistré(s) avec succès dans votre calendrier !"
            showingAlert = true
            
        case .failure(let error):
            alertMessage = "Erreur lors de l'enregistrement: \(error.localizedDescription)"
            showingAlert = true
        }
        
        isLoading = false
    }
    
    private func formatPlanningDate() -> String {
        let slots = storageService.getPendingTimeSlots()
        guard !slots.isEmpty else {
            return "inconnu"
        }
        
        // Trouver le slot avec la date la plus éloignée
        let furthestSlot = slots.max { slot1, slot2 in
            slot1.actualDate < slot2.actualDate
        }
        
        guard let lastSlot = furthestSlot else {
            return "inconnu"
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        
        return formatter.string(from: lastSlot.actualDate)
    }
    
    @MainActor
    private func showConflictAlert(message: String, timeSlots: [TimeSlot]) async {
        return await withCheckedContinuation { continuation in
            let alert = UIAlertController(
                title: "Conflits détectés",
                message: message,
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "Continuer", style: .default) { _ in
                Task {
                    await self.performSaveToCalendar(timeSlots: timeSlots)
                }
                continuation.resume()
            })
            
            alert.addAction(UIAlertAction(title: "Annuler", style: .cancel) { _ in
                self.isLoading = false
                continuation.resume()
            })
            
            // Présenter l'alerte
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootViewController = window.rootViewController {
                
                var topController = rootViewController
                while let presentedViewController = topController.presentedViewController {
                    topController = presentedViewController
                }
                
                topController.present(alert, animated: true)
            } else {
                // Fallback si on ne peut pas présenter l'alerte
                self.alertMessage = "Conflits détectés. Vérifiez votre calendrier."
                self.showingAlert = true
                self.isLoading = false
                continuation.resume()
            }
        }
    }
    
    private func updatePlanning() {
        Task {
            if storageService.getPendingTimeSlots().isEmpty {
                await MainActor.run {
                    self.alertMessage = "Aucun créneau en attente à synchroniser."
                    self.showingAlert = true
                }
                return
            }
            
            // Mettre à jour le planning avec les créneaux en attente
            await saveToCalendar()
        }
    }
    
    // MARK: - Premium Views
    
    // MARK: - Fonctions utilitaires
    private func getCurrentMonth() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: Date()).capitalized
    }

    private func getCurrentThemeGradient() -> LinearGradient {
        return LinearGradient(
            colors: [Color.workBlue, Color.premiumIndigo],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func getLastUpdateDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: Date())
    }
    
    // MARK: - Premium Header View
    var premiumHeaderView: some View {
        VStack(alignment: .leading, spacing: PremiumSpacing.medium) {
            // Hero Title avec gradient mesh
            HStack {
                VStack(alignment: .leading, spacing: PremiumSpacing.small) {
                    Text("Planning Manager")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.label)
                    
                    Text(getCurrentMonth())
                        .font(.system(size: 34, weight: .bold, design: .default))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Spacer()
                
                // Quick stats
                VStack(alignment: .trailing, spacing: PremiumSpacing.tiny) {
                    Text("\(storageService.getPendingTimeSlots().count)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("créneaux")
                        .font(.captionText)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(PremiumSpacing.regular)
            .background(
                RoundedRectangle(cornerRadius: PremiumCornerRadius.large)
                    .fill(getCurrentThemeGradient())
                    .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 6)
            )
        }
    }
    
    // MARK: - Premium Planning Info View
    var premiumPlanningInfoView: some View {
        HStack(spacing: PremiumSpacing.medium) {
            Circle()
                .fill(Color.workBlue.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "calendar.badge.checkmark")
                        .font(.title3)
                        .foregroundColor(Color.workBlue)
                )
            
            VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                Text("Planning à jour")
                    .font(.cardTitle)
                    .foregroundColor(.label)
                
                Text("Jusqu'au \(getLastUpdateDateString())")
                    .font(.captionText)
                    .foregroundColor(.secondaryLabel)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundColor(Color.successGreen)
        }
        .padding(PremiumSpacing.regular)
        .premiumCard(shadow: PremiumShadow.soft)
    }
    
    // MARK: - Premium Main Buttons View
    var premiumMainButtonsView: some View {
        VStack(spacing: PremiumSpacing.medium) {
            // Bouton principal - Créer
            Button(action: {
                if isCalendarSelected() {
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    showingNewSlotView = true
                } else {
                    showCalendarSelectionAlert()
                }
            }) {
                HStack(spacing: PremiumSpacing.medium) {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: PremiumIcons.plus)
                                .font(.title3)
                                .foregroundColor(.white)
                        )
                    
                    VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                        Text("Créer un nouveau créneau")
                            .font(.cardTitle)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("Ajouter des horaires de travail")
                            .font(.captionText)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(PremiumSpacing.regular)
                .background(
                    RoundedRectangle(cornerRadius: PremiumCornerRadius.medium)
                        .fill(LinearGradient(
                            colors: [Color.workBlue, Color.premiumIndigo],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                )
                .shadow(color: Color.workBlue.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
            .scaleEffect(1.0)
            .animation(PremiumAnimation.quick, value: false)
            
            // Boutons secondaires
            HStack(spacing: PremiumSpacing.medium) {
                // Préréglages
                Button(action: {
                    showingPresetsView = true
                }) {
                    HStack(spacing: PremiumSpacing.small) {
                        Image(systemName: PremiumIcons.preset)
                            .font(.title3)
                            .foregroundColor(Color.premiumTeal)
                        
                        VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                            Text("Préréglages")
                                .font(.bodyText)
                                .foregroundColor(.label)
                            
                            Text("Modèles rapides")
                                .font(.captionText)
                                .foregroundColor(.secondaryLabel)
                        }
                        
                        Spacer()
                    }
                    .padding(PremiumSpacing.regular)
                    .premiumCard()
                }
                .buttonStyle(PlainButtonStyle())
                
                // Mettre à jour
                Button(action: {
                    updatePlanning()
                }) {
                    HStack(spacing: PremiumSpacing.small) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title3)
                            .foregroundColor(Color.successGreen)
                        
                        VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                            Text("Mettre à jour")
                                .font(.bodyText)
                                .foregroundColor(.label)
                            
                            Text("Synchroniser")
                                .font(.captionText)
                                .foregroundColor(.secondaryLabel)
                        }
                        
                        Spacer()
                    }
                    .padding(PremiumSpacing.regular)
                    .premiumCard()
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(isLoading)
                .opacity(isLoading ? 0.6 : 1.0)
            }
        }
    }
    
    // MARK: - Premium Pending Slots View
    var premiumPendingSlotsView: some View {
        VStack(spacing: PremiumSpacing.medium) {
            if !storageService.getPendingTimeSlots().isEmpty {
                HStack {
                    Text("Créneaux en attente")
                        .font(.cardTitle)
                        .foregroundColor(.label)
                    
                    Spacer()
                    
                    Text("\(storageService.getPendingTimeSlots().count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, PremiumSpacing.small)
                        .padding(.vertical, PremiumSpacing.tiny)
                        .background(Color.workBlue)
                        .clipShape(Capsule())
                }
                
                LazyVStack(spacing: PremiumSpacing.small) {
                    ForEach(storageService.getPendingTimeSlots()) { slot in
                        TimeSlotRowView(timeSlot: slot, onDelete: {
                            storageService.removePendingTimeSlot(slot)
                        })
                    }
                }
                .premiumCard()
            }
        }
    }
    
    // MARK: - Premium Calendar Help View
    var premiumCalendarHelpView: some View {
        Group {
            if !isCalendarSelected() {
                VStack(spacing: PremiumSpacing.medium) {
                    HStack(spacing: PremiumSpacing.medium) {
                        Circle()
                            .fill(Color.warningOrange.opacity(0.1))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.title3)
                                    .foregroundColor(Color.warningOrange)
                            )
                        
                        VStack(alignment: .leading, spacing: PremiumSpacing.tiny) {
                            Text("Calendrier requis")
                                .font(.cardTitle)
                                .foregroundColor(.label)
                            
                            Text("Sélectionnez un calendrier dans les paramètres")
                                .font(.captionText)
                                .foregroundColor(.secondaryLabel)
                        }
                        
                        Spacer()
                        
                        Button("Paramètres") {
                            showingSettingsView = true
                        }
                        .font(.captionText)
                        .foregroundColor(Color.workBlue)
                    }
                }
                .padding(PremiumSpacing.regular)
                .premiumCard(shadow: PremiumShadow.soft)
            }
        }
    }
}

#Preview {
    ContentView()
}
