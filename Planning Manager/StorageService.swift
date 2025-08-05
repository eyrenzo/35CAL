//
//  StorageService.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import Foundation

// MARK: - Service de stockage local
class StorageService: ObservableObject {
    static let shared = StorageService()
    
    @Published var appState = AppState()
    
    private let userDefaults = UserDefaults.standard
    private let appStateKey = "PlanningManagerAppState"
    
    private init() {
        loadAppState()
        setupDefaultPresets()
    }
    
    // MARK: - Gestion de l'état général
    private func loadAppState() {
        guard let data = userDefaults.data(forKey: appStateKey),
              let decodedState = try? JSONDecoder().decode(AppState.self, from: data) else {
            appState = AppState()
            return
        }
        appState = decodedState
    }
    
    private func saveAppState() {
        guard let data = try? JSONEncoder().encode(appState) else { return }
        userDefaults.set(data, forKey: appStateKey)
    }
    
    // MARK: - Gestion des créneaux en attente
    func addPendingTimeSlot(_ timeSlot: TimeSlot) {
        appState.pendingTimeSlots.append(timeSlot)
        saveAppState()
    }
    
    func removePendingTimeSlot(_ timeSlot: TimeSlot) {
        appState.pendingTimeSlots.removeAll { $0.id == timeSlot.id }
        saveAppState()
    }
    
    func clearPendingTimeSlots() {
        appState.pendingTimeSlots.removeAll()
        saveAppState()
    }
    
    func getPendingTimeSlots() -> [TimeSlot] {
        return appState.pendingTimeSlots.sorted { $0.fullStartDate < $1.fullStartDate }
    }
    
    // MARK: - Gestion de la date de mise à jour
    func updateLastUpdateDate(_ date: Date) {
        appState.lastUpdateDate = date
        saveAppState()
    }
    
    func getLastUpdateDate() -> Date? {
        return appState.lastUpdateDate
    }
    
    // MARK: - Gestion des presets
    private func setupDefaultPresets() {
        // Ajouter les presets par défaut s'ils n'existent pas déjà
        if appState.customPresets.isEmpty {
            appState.customPresets = WorkPreset.defaultPresets
            saveAppState()
        }
    }
    
    func addCustomPreset(_ preset: WorkPreset) {
        appState.customPresets.append(preset)
        saveAppState()
    }
    
    func removeCustomPreset(_ preset: WorkPreset) {
        appState.customPresets.removeAll { $0.id == preset.id }
        saveAppState()
    }
    
    func getAllPresets() -> [WorkPreset] {
        return appState.customPresets.sorted { $0.name < $1.name }
    }
    
    // MARK: - Gestion des autorisations calendrier
    func setCalendarAuthorization(_ isAuthorized: Bool) {
        appState.isCalendarAuthorized = isAuthorized
        saveAppState()
    }
    
    func isCalendarAuthorized() -> Bool {
        return appState.isCalendarAuthorized
    }
    
    // MARK: - Gestion du titre personnalisable
    func setEventTitle(_ title: String) {
        appState.eventTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Travail" : title
        saveAppState()
    }
    
    func getEventTitle() -> String {
        return appState.eventTitle
    }
    
    // MARK: - Utilitaires
    func getFormattedLastUpdateDate() -> String {
        guard let lastUpdate = appState.lastUpdateDate else {
            return "Jamais mis à jour"
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "fr_FR")
        
        return formatter.string(from: lastUpdate)
    }
    
    // Calcule jusqu'à quelle date le planning est à jour
    func getPlanningCoverage() -> String {
        guard !appState.pendingTimeSlots.isEmpty else {
            return "Aucun créneau en attente"
        }
        
        let sortedSlots = getPendingTimeSlots()
        guard let lastSlot = sortedSlots.last else {
            return "Aucun créneau en attente"
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "fr_FR")
        
        return formatter.string(from: lastSlot.actualDate)
    }
    
    // Compte le nombre de créneaux par semaine
    func getSlotCountByWeek() -> [WeekOffset: Int] {
        var counts: [WeekOffset: Int] = [:]
        
        for slot in appState.pendingTimeSlots {
            counts[slot.weekOffset, default: 0] += 1
        }
        
        return counts
    }
    
    // Vérifie s'il y a des conflits d'horaires
    func hasTimeConflicts() -> Bool {
        let slots = getPendingTimeSlots()
        
        for i in 0..<slots.count {
            for j in (i+1)..<slots.count {
                let slot1 = slots[i]
                let slot2 = slots[j]
                
                // Même jour et semaine
                if slot1.weekOffset == slot2.weekOffset && slot1.weekday == slot2.weekday {
                    // Vérifier si les horaires se chevauchent
                    let start1 = slot1.fullStartDate
                    let end1 = slot1.fullEndDate
                    let start2 = slot2.fullStartDate
                    let end2 = slot2.fullEndDate
                    
                    if (start1 < end2 && end1 > start2) {
                        return true
                    }
                }
            }
        }
        
        return false
    }
    
    // Obtient les conflits détaillés
    func getTimeConflicts() -> [(TimeSlot, TimeSlot)] {
        var conflicts: [(TimeSlot, TimeSlot)] = []
        let slots = getPendingTimeSlots()
        
        for i in 0..<slots.count {
            for j in (i+1)..<slots.count {
                let slot1 = slots[i]
                let slot2 = slots[j]
                
                if slot1.weekOffset == slot2.weekOffset && slot1.weekday == slot2.weekday {
                    let start1 = slot1.fullStartDate
                    let end1 = slot1.fullEndDate
                    let start2 = slot2.fullStartDate
                    let end2 = slot2.fullEndDate
                    
                    if (start1 < end2 && end1 > start2) {
                        conflicts.append((slot1, slot2))
                    }
                }
            }
        }
        
        return conflicts
    }
    
    // MARK: - Gestion de l'affichage des minutes
    func setShowMinutesInTitle(_ show: Bool) {
        appState.showMinutesInTitle = show
        saveAppState()
    }
    
    func getShowMinutesInTitle() -> Bool {
        return appState.showMinutesInTitle
    }
    
    // MARK: - Gestion des paramètres de notification
    func setNotificationSettings(_ settings: NotificationSettings) {
        appState.notificationSettings = settings
        saveAppState()
    }
    
    func getNotificationSettings() -> NotificationSettings {
        return appState.notificationSettings
    }
    
    // MARK: - Calcul des minutes de pause
    func calculateBreakMinutes(for timeSlot: TimeSlot) -> Int {
        let calendar = Calendar.current
        let startComponents = calendar.dateComponents([.hour, .minute], from: timeSlot.startTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: timeSlot.endTime)
        
        guard let startHour = startComponents.hour, let startMinute = startComponents.minute,
              let endHour = endComponents.hour, let endMinute = endComponents.minute else {
            return 0
        }
        
        let startMinutes = startHour.minutes + startMinute
        let endMinutes = endHour.minutes + endMinute
        
        let durationMinutes = endMinutes - startMinutes
        return max(0, durationMinutes / 20) // Formule : [durée en minutes / 20]
    }
    
    // MARK: - Détection de conflits avec calendrier existant
    func checkExistingCalendarConflicts(for slots: [TimeSlot]) async -> [(TimeSlot, String)] {
        // Cette méthode sera implémentée avec CalendarService
        // Pour l'instant, retourne vide
        return []
    }
    
    // MARK: - Gestion du calendrier sélectionné
    func setSelectedCalendarId(_ calendarId: String?) {
        appState.selectedCalendarId = calendarId
        saveAppState()
    }
    
    func getSelectedCalendarId() -> String? {
        return appState.selectedCalendarId
    }
    
    // MARK: - Theme Selection
    func getSelectedTheme() -> ColorTheme {
        return appState.selectedTheme
    }
    
    func saveSelectedTheme(_ theme: ColorTheme) {
        appState.selectedTheme = theme
        saveAppState()
    }
}

private extension Int {
    var minutes: Int {
        return self * 60
    }
}
