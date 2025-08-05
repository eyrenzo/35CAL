//
//  SettingsView.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import EventKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storageService = StorageService.shared
    @StateObject private var calendarService = CalendarService.shared
    @StateObject private var notificationService = NotificationService.shared
    
    @State private var showingClearAlert = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var eventTitle = ""
    @State private var showMinutesInTitle = false
    @State private var notificationSettings = NotificationSettings()
    @State private var selectedCalendarId: String?
    @State private var availableCalendars: [EKCalendar] = []
    @State private var selectedTheme: ColorTheme = .classic
    
    var body: some View {
        mainContentView
            .alert("Paramètres", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .alert("Vider les créneaux", isPresented: $showingClearAlert) {
                Button("Vider", role: .destructive) {
                    clearPendingSlots()
                }
                Button("Annuler", role: .cancel) { }
            } message: {
                Text("Êtes-vous sûr de vouloir supprimer tous les créneaux en attente ?")
            }
            .onAppear {
                loadEventTitle()
                loadSelectedCalendar()
                loadSelectedTheme()
            }
    }
    
    private var mainContentView: some View {
        NavigationView {
            scrollContentView
                .background(Color.systemGroupedBackground)
                .navigationTitle("")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Fermer") {
                            dismiss()
                        }
                    }
                }
        }
    }
    
    private var scrollContentView: some View {
        ScrollView {
            LazyVStack(spacing: PremiumSpacing.massive) {
                headerView
                sectionsView
            }
            .padding(.horizontal, PremiumSpacing.large)
            .padding(.bottom, PremiumSpacing.massive)
        }
    }
    
    private var headerView: some View {
        VStack(spacing: PremiumSpacing.medium) {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(Color.workBlue)
            
            Text("Paramètres")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color.label)
        }
        .padding(.top, PremiumSpacing.large)
    }
    
    private var sectionsView: some View {
        VStack(spacing: PremiumSpacing.large) {
            // Section Permissions
            professionalSection("Autorisations", icon: "lock.shield") { permissionsSection }
            
            // Section Calendrier
            professionalSection("Calendrier", icon: "calendar.badge.plus") { calendarSelectionSection }
            
            // Section Personnalisation
            professionalSection("Personnalisation", icon: "paintbrush.pointed") { customizationSection }
            
            // Section Thème
            professionalSection("Apparence", icon: "paintbrush.fill") { themeSection }
            
            // Section Notifications
            professionalSection("Notifications", icon: "bell.badge") { notificationSection }
            
            // Section Gestion des données
            professionalSection("Données", icon: "externaldrive.badge.icloud") { dataManagementSection }
            
            // Section Statistiques
            professionalSection("Statistiques", icon: "chart.xyaxis.line") { statisticsSection }
            
            // Section À propos
            professionalSection("À propos", icon: "info.circle") { aboutSection }
        }
    }
    
    // MARK: - Permissions Section
    private var permissionsSection: some View {
        Section {
            // Autorisation Calendrier
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.blue)
                    .frame(width: 25)
                
                VStack(alignment: .leading) {
                    Text("Accès au calendrier")
                        .font(.subheadline)
                    
                    Text(calendarAuthorizationStatus)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(calendarService.isAuthorized ? "Autorisé" : "Autoriser") {
                    Task {
                        await requestCalendarPermission()
                    }
                }
                .disabled(calendarService.isAuthorized || isLoading)
                .foregroundColor(calendarService.isAuthorized ? .green : .blue)
            }
            
            // Autorisation Notifications
            HStack {
                Image(systemName: "bell")
                    .foregroundColor(.orange)
                    .frame(width: 25)
                
                VStack(alignment: .leading) {
                    Text("Notifications")
                        .font(.subheadline)
                    
                    Text(notificationAuthorizationStatus)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(notificationService.isAuthorized ? "Autorisées" : "Autoriser") {
                    Task {
                        await requestNotificationPermission()
                    }
                }
                .disabled(notificationService.isAuthorized || isLoading)
                .foregroundColor(notificationService.isAuthorized ? .green : .blue)
            }
        } footer: {
            Text("Les autorisations sont nécessaires pour enregistrer vos créneaux dans le calendrier et recevoir des rappels.")
        }
    }
    
    // MARK: - Customization Section
    private var customizationSection: some View {
        Section {
            // Titre des événements
            HStack {
                Image(systemName: "textformat")
                    .foregroundColor(.blue)
                    .frame(width: 25)
                
                VStack(alignment: .leading) {
                    Text("Titre des événements")
                        .font(.subheadline)
                    
                    TextField("Ex: Travail Lidl", text: $eventTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            saveEventTitle()
                        }
                }
            }
            
            // Toggle affichage des minutes
            HStack {
                Image(systemName: "clock.badge.checkmark")
                    .foregroundColor(.purple)
                    .frame(width: 25)
                
                VStack(alignment: .leading) {
                    Text("Afficher les minutes")
                        .font(.subheadline)
                    
                    Text("Affiche les minutes de pause dans le titre")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $showMinutesInTitle)
                                    .onChange(of: showMinutesInTitle) {
                    saveShowMinutes()
                }
            }
            
            // Exemple d'affichage
            VStack(alignment: .leading, spacing: 4) {
                Text("Aperçu:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if showMinutesInTitle {
                    Text("\"\(eventTitle.isEmpty ? "Travail" : eventTitle) (21)\"")
                        .font(.caption)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                } else {
                    Text("\"\(eventTitle.isEmpty ? "Travail Lidl" : eventTitle)\"")
                        .font(.caption)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            .padding(.leading, 35)
        }  footer: {
            Text("Les minutes entre parenthèses indiquent la durée des pauses calculées automatiquement (3mn par heures de travail effectuées)")
        }
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        Section {
            StatisticRowView(
                icon: "calendar.badge.plus",
                title: "Créneaux en attente",
                value: "\(storageService.getPendingTimeSlots().count)",
                color: .blue
            )
            
            StatisticRowView(
                icon: "clock.badge.checkmark",
                title: "Dernière mise à jour",
                value: storageService.getFormattedLastUpdateDate(),
                color: .green
            )
            
            StatisticRowView(
                icon: "bookmark.fill",
                title: "Presets enregistrés",
                value: "\(storageService.getAllPresets().count)",
                color: .purple
            )
            
            if storageService.hasTimeConflicts() {
                StatisticRowView(
                    icon: "exclamationmark.triangle.fill",
                    title: "Conflits détectés",
                    value: "\(storageService.getTimeConflicts().count)",
                    color: .orange
                )
            }
        }
    }
    
    // MARK: - Calendar Selection Section
    private var calendarSelectionSection: some View {
        Section {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(.blue)
                        .frame(width: 25)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Calendrier de destination")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("Choisissez où créer vos nouveaux événements")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                if calendarService.isAuthorized {
                    if availableCalendars.isEmpty {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.orange)
                            Text("Aucun calendrier disponible")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    } else {
                        VStack(spacing: 8) {
                            ForEach(availableCalendars, id: \.calendarIdentifier) { calendar in
                                HStack {
                                    Circle()
                                        .fill(Color(calendar.cgColor))
                                        .frame(width: 12, height: 12)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(calendar.title)
                                            .font(.subheadline)
                                        if let source = calendar.source {
                                            Text(source.title)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedCalendarId == calendar.calendarIdentifier {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    }
                                }
                                .padding(.vertical, 4)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedCalendarId = calendar.calendarIdentifier
                                    saveSelectedCalendar()
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                } else {
                    HStack {
                        Image(systemName: "lock.circle")
                            .foregroundColor(.orange)
                        Text("Autorisez l'accès au calendrier pour voir les options")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button("Autoriser") {
                            Task {
                                await requestCalendarPermission()
                                loadSelectedCalendar() // Recharger la liste après autorisation
                            }
                        }
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                    }
                    .padding(.vertical, 8)
                }
            }
        } footer: {
            if let selectedCalendarName = availableCalendars.first(where: { $0.calendarIdentifier == selectedCalendarId })?.title {
                Text("Les nouveaux événements seront créés dans \"\(selectedCalendarName)\"")
            } else {
                Text("Sélectionnez un calendrier pour y créer vos événements de planning.")
            }
        }
    }
    
    // MARK: - Data Management Section
    private var dataManagementSection: some View {
        Section {
            Button(action: {
                showingClearAlert = true
            }) {
                HStack {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .frame(width: 25)
                    
                    Text("Vider les créneaux en attente")
                        .foregroundColor(.red)
                }
            }
            .disabled(storageService.getPendingTimeSlots().isEmpty)
            
            Button(action: {
                Task {
                    await clearCalendarEvents()
                }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .frame(width: 25)
                    } else {
                        Image(systemName: "calendar.badge.minus")
                            .foregroundColor(.orange)
                            .frame(width: 25)
                    }
                    
                    Text("Supprimer tous les événements du calendrier")
                        .foregroundColor(.orange)
                }
            }
            .disabled(!calendarService.isAuthorized || isLoading)
            
            Button(action: {
                clearAllNotifications()
            }) {
                HStack {
                    Image(systemName: "bell.slash")
                        .foregroundColor(.gray)
                        .frame(width: 25)
                    
                    Text("Annuler toutes les notifications")
                        .foregroundColor(.gray)
                }
            }
            .disabled(!notificationService.isAuthorized)
        } footer: {
            Text("Attention: ces actions sont irréversibles.")
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        Section {
            // Description de l'application
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(.blue)
                        .frame(width: 25)
                    
                    Text("Planning Manager")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Text("v1.0")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
                
                Text("Application personnelle de gestion de planning pour salariés avec synchronisation calendrier et notifications automatiques.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.leading, 35)
            }
            
            // Informations développeur
            HStack {
                Image(systemName: "person.crop.circle.badge.checkmark")
                    .foregroundColor(.green)
                    .frame(width: 25)
                
                VStack(alignment: .leading) {
                    Text("Développé par")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Enzo Eyere")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("🚀")
                    .font(.title2)
            }
            
            // Fonctionnalités clés
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .frame(width: 25)
                    
                    Text("Fonctionnalités")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("• Planning rapide en cinq étapes")
                    Text("• Synchronisation avec Apple Calendar")
                    Text("• Gestion des créneaux coupés")
                    Text("• Calcul automatique des temps de pauses")
                    Text("• Notifications personnalisables")
                    Text("• Détection de conflits")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 35)
            }
        } footer: {
            Text("Cette application a été développée spécialement pour optimiser la gestion du planning de travail. Toutes les données restent privées sur votre appareil.")
        }
    }
    
    // MARK: - Computed Properties
    private var calendarAuthorizationStatus: String {
        switch calendarService.authorizationStatus {
        case .authorized:
            return "Autorisé"
        case .denied:
            return "Refusé - Aller dans Réglages"
        case .notDetermined:
            return "Non demandé"
        case .restricted:
            return "Restreint"
        case .fullAccess:
            return "Accès complet"
        case .writeOnly:
            return "Écriture seulement"
        @unknown default:
            return "Inconnu"
        }
    }
    
    private var notificationAuthorizationStatus: String {
        switch notificationService.authorizationStatus {
        case .authorized:
            return "Autorisées"
        case .denied:
            return "Refusées - Aller dans Réglages"
        case .notDetermined:
            return "Non demandées"
        case .provisional:
            return "Provisoires"
        case .ephemeral:
            return "Éphémères"
        @unknown default:
            return "Inconnu"
        }
    }
    
    // MARK: - Methods
    private func requestCalendarPermission() async {
        isLoading = true
        let success = await calendarService.requestCalendarAccess()
        isLoading = false
        
        if success {
            alertMessage = "Accès au calendrier autorisé avec succès !"
        } else {
            alertMessage = "L'autorisation du calendrier a été refusée. Vous pouvez l'autoriser dans les Réglages de votre iPhone."
        }
        showingAlert = true
    }
    
    private func requestNotificationPermission() async {
        isLoading = true
        let success = await notificationService.requestNotificationPermission()
        isLoading = false
        
        if success {
            alertMessage = "Notifications autorisées avec succès !"
            // Programmer le rappel du lundi
            let mondayScheduled = await notificationService.scheduleMondayReminder()
            if !mondayScheduled {
                // Impossible de programmer le rappel du lundi
            }
        } else {
            alertMessage = "Les notifications ont été refusées. Vous pouvez les autoriser dans les Réglages de votre iPhone."
        }
        showingAlert = true
    }
    
    private func clearPendingSlots() {
        storageService.clearPendingTimeSlots()
        alertMessage = "Tous les créneaux en attente ont été supprimés."
        showingAlert = true
    }
    
    private func clearCalendarEvents() async {
        isLoading = true
        let result = await calendarService.removeAllPlanningEvents()
        isLoading = false
        
        switch result {
        case .success(let count):
            alertMessage = "\(count) événement(s) supprimé(s) du calendrier."
        case .failure(let error):
            alertMessage = "Erreur lors de la suppression: \(error.localizedDescription)"
        }
        showingAlert = true
    }
    
    private func clearAllNotifications() {
        notificationService.clearAllNotifications()
        alertMessage = "Toutes les notifications ont été annulées."
        showingAlert = true
    }
    
    // MARK: - Gestion du titre personnalisé
}

// MARK: - Statistic Row View
struct StatisticRowView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 25)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.subheadline)
                
                Text(value)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - SettingsView Extensions
extension SettingsView {
    // MARK: - Notification Section
    private var notificationSection: some View {
        Section {
            // Toggle principal
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "bell.badge")
                        .foregroundColor(.orange)
                        .frame(width: 25)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Rappels de mise à jour")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("Notification automatique pour mettre à jour le planning")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $notificationSettings.isEnabled)
                        .onChange(of: notificationSettings.isEnabled) {
                            saveNotificationSettings()
                        }
                }
                
                if notificationSettings.isEnabled {
                    // Configuration des notifications
                    VStack(spacing: 12) {
                        // Jour de la semaine
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(.blue)
                                    .font(.caption)
                                Text("Jour de la semaine")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                Spacer()
                            }
                            
                            Picker("Jour", selection: $notificationSettings.weekday) {
                                ForEach(NotificationWeekday.allCases, id: \.self) { day in
                                    Text(day.displayName).tag(day)
                                }
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: notificationSettings.weekday) {
                                saveNotificationSettings()
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        
                        // Heure
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "clock")
                                    .foregroundColor(.green)
                                    .font(.caption)
                                Text("Heure de rappel")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                Spacer()
                            }
                            
                            HStack(spacing: 8) {
                                VStack(spacing: 4) {
                                    Text("Heure")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Picker("Heure", selection: $notificationSettings.hour) {
                                        ForEach(0...23, id: \.self) { hour in
                                            Text(String(format: "%02d", hour)).tag(hour)
                                        }
                                    }
                                    .pickerStyle(.wheel)
                                    .frame(height: 80)
                                    .onChange(of: notificationSettings.hour) {
                                        saveNotificationSettings()
                                    }
                                }
                                
                                Text(":")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .padding(.top, 16)
                                
                                VStack(spacing: 4) {
                                    Text("Minutes")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Picker("Minutes", selection: $notificationSettings.minute) {
                                        ForEach([0, 15, 30, 45], id: \.self) { minute in
                                            Text(String(format: "%02d", minute)).tag(minute)
                                        }
                                    }
                                    .pickerStyle(.wheel)
                                    .frame(height: 80)
                                    .onChange(of: notificationSettings.minute) {
                                        saveNotificationSettings()
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        
                        // Fréquence
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "repeat")
                                    .foregroundColor(.purple)
                                    .font(.caption)
                                Text("Fréquence")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                Spacer()
                            }
                            
                            Picker("Fréquence", selection: $notificationSettings.frequency) {
                                ForEach(NotificationFrequency.allCases, id: \.self) { freq in
                                    Text(freq.displayName).tag(freq)
                                }
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: notificationSettings.frequency) {
                                saveNotificationSettings()
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                    .padding(.top, 8)
                }
            }
        } footer: {
            if notificationSettings.isEnabled {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Rappel configuré:")
                        .font(.caption)
                        .fontWeight(.medium)
                    Text("\(notificationSettings.frequency.displayName) le \(notificationSettings.weekday.displayName) à \(String(format: "%02d:%02d", notificationSettings.hour, notificationSettings.minute))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            } else {
                Text("Activez les rappels pour recevoir des notifications de mise à jour du planning.")
                    .font(.caption)
            }
        }
    }
    
    private func loadEventTitle() {
        eventTitle = storageService.getEventTitle()
        showMinutesInTitle = storageService.getShowMinutesInTitle()
        notificationSettings = storageService.getNotificationSettings()
    }
    
    private func saveEventTitle() {
        storageService.setEventTitle(eventTitle)
    }
    
    private func saveShowMinutes() {
        storageService.setShowMinutesInTitle(showMinutesInTitle)
    }
    
    private func saveNotificationSettings() {
        storageService.setNotificationSettings(notificationSettings)
        
        // Programmer les nouvelles notifications
        Task {
            await scheduleCustomNotifications()
        }
    }
    
    private func scheduleCustomNotifications() async {
        if notificationSettings.isEnabled {
            let success = await notificationService.scheduleCustomReminder(settings: notificationSettings)
            if !success {
                // Afficher une alerte en cas d'échec
                DispatchQueue.main.async {
                    self.alertMessage = "Impossible de programmer les notifications. Vérifiez les autorisations."
                    self.showingAlert = true
                }
            }
        } else {
            // Supprimer toutes les notifications
            notificationService.clearAllNotifications()
        }
    }
    
    private func loadSelectedCalendar() {
        selectedCalendarId = storageService.getSelectedCalendarId()
        if calendarService.isAuthorized {
            availableCalendars = calendarService.getAvailableCalendars()
        }
    }
    
    private func saveSelectedCalendar() {
        storageService.setSelectedCalendarId(selectedCalendarId)
    }
    
    // MARK: - Theme Management
    private func loadSelectedTheme() {
        selectedTheme = storageService.getSelectedTheme()
    }
    
    private func saveSelectedTheme() {
        storageService.saveSelectedTheme(selectedTheme)
    }
    
    // MARK: - Professional Section Wrapper
    @ViewBuilder
    private func professionalSection<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: PremiumSpacing.large) {
            // En-tête de section
            HStack(spacing: PremiumSpacing.medium) {
                Image(systemName: icon)
                    .font(.sectionTitle)
                    .foregroundColor(Color.workBlue)
                    .frame(width: 24)
                
                Text(title)
                    .font(.sectionTitle)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.label)
                
                Spacer()
            }
            
            // Contenu de la section
            content()
        }
        .padding(PremiumSpacing.large)
        .premiumCard()
    }
    
    private var themeSection: some View {
        Section {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "paintbrush.fill")
                        .foregroundColor(.purple)
                        .frame(width: 25)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Thème de couleur")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text("Personnalisez l'apparence du titre")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(ColorTheme.allCases, id: \.self) { theme in
                        ModernThemeButton(
                            theme: theme,
                            isSelected: selectedTheme == theme
                        ) {
                            selectedTheme = theme
                            saveSelectedTheme()
                            
                            // Feedback haptique
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                        }
                    }
                }
            }
        } footer: {
            Text("Le thème sélectionné sera appliqué à la page d'accueil.")
        }
    }
}

// MARK: - Modern Theme Button (Apple Design Guidelines)
private struct ModernThemeButton: View {
    let theme: ColorTheme
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // Preview du dégradé avec design Apple moderne
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: theme.colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 56)
                    .overlay(
                        Text(theme.emoji)
                            .font(.title3)
                            .scaleEffect(isSelected ? 1.1 : 1.0)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? Color.accentColor : Color.clear,
                                lineWidth: 3
                            )
                    )
                    .shadow(
                        color: isSelected ? Color.accentColor.opacity(0.3) : Color.black.opacity(0.1),
                        radius: isSelected ? 8 : 2,
                        x: 0,
                        y: isSelected ? 4 : 1
                    )
                    .scaleEffect(isSelected ? 1.05 : 1.0)
                
                // Nom du thème
                Text(theme.displayName)
                    .font(.caption2)
                    .fontWeight(isSelected ? .semibold : .medium)
                    .foregroundColor(isSelected ? .accentColor : .secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SettingsView()
}
