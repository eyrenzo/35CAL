//
//  CalendarService.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import Foundation
import EventKit
import UIKit

// MARK: - Service d'intégration calendrier
class CalendarService: ObservableObject {
    static let shared = CalendarService()
    
    private let eventStore = EKEventStore()
    private let calendarTitle = "Planning Lidl"
    
    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published var isAuthorized: Bool = false
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Gestion des autorisations
    func checkAuthorizationStatus() {
        if #available(iOS 17.0, *) {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            isAuthorized = authorizationStatus == .fullAccess
        } else {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            isAuthorized = authorizationStatus == .authorized
        }
        
        // Mettre à jour le stockage
        StorageService.shared.setCalendarAuthorization(isAuthorized)
    }
    
    func requestCalendarAccess() async -> Bool {
        return await withCheckedContinuation { continuation in
            if #available(iOS 17.0, *) {
                eventStore.requestFullAccessToEvents { [weak self] granted, error in
                    DispatchQueue.main.async {
                        self?.authorizationStatus = EKEventStore.authorizationStatus(for: .event)
                        self?.isAuthorized = granted && error == nil
                        
                        // Mettre à jour le stockage
                        StorageService.shared.setCalendarAuthorization(self?.isAuthorized ?? false)
                        
                        continuation.resume(returning: granted && error == nil)
                    }
                }
            } else {
                eventStore.requestAccess(to: .event) { [weak self] granted, error in
                    DispatchQueue.main.async {
                        self?.authorizationStatus = EKEventStore.authorizationStatus(for: .event)
                        self?.isAuthorized = granted && error == nil
                        
                        // Mettre à jour le stockage
                        StorageService.shared.setCalendarAuthorization(self?.isAuthorized ?? false)
                        
                        continuation.resume(returning: granted && error == nil)
                    }
                }
            }
        }
    }
    
    // MARK: - Gestion du calendrier
    func getAvailableCalendars() -> [EKCalendar] {
        guard isAuthorized else { return [] }
        return eventStore.calendars(for: .event).filter { $0.allowsContentModifications }
    }
    
    private func getSelectedCalendar() -> EKCalendar? {
        guard isAuthorized else { return nil }
        
        // Utiliser UNIQUEMENT le calendrier sélectionné par l'utilisateur
        if let selectedId = StorageService.shared.getSelectedCalendarId() {
            let calendars = eventStore.calendars(for: .event)
            if let selectedCalendar = calendars.first(where: { $0.calendarIdentifier == selectedId }) {
                return selectedCalendar
            }
        }
        
        // Plus de fallback automatique - l'utilisateur DOIT choisir un calendrier
        return nil
    }
    
    private func getOrCreatePlanningCalendar() -> EKCalendar? {
        // Chercher un calendrier existant
        let calendars = eventStore.calendars(for: .event)
        if let existingCalendar = calendars.first(where: { $0.title == calendarTitle }) {
            return existingCalendar
        }
        
        // Créer un nouveau calendrier s'il n'existe pas
        let newCalendar = EKCalendar(for: .event, eventStore: eventStore)
        newCalendar.title = calendarTitle
        newCalendar.cgColor = UIColor.systemBlue.cgColor
        
        // Utiliser la source par défaut
        if let defaultSource = eventStore.defaultCalendarForNewEvents?.source {
            newCalendar.source = defaultSource
        } else if let source = eventStore.sources.first(where: { $0.sourceType == .local }) {
            newCalendar.source = source
        } else {
            return nil
        }
        
        do {
            try eventStore.saveCalendar(newCalendar, commit: true)
            return newCalendar
        } catch {
                            // Erreur lors de la création du calendrier
            return nil
        }
    }
    
    // MARK: - Gestion des événements
    func addTimeSlotToCalendar(_ timeSlot: TimeSlot) async -> Result<Void, CalendarError> {
        guard isAuthorized else {
            return .failure(.notAuthorized)
        }
        
        guard let calendar = getSelectedCalendar() else {
            return .failure(.noCalendarSelected)
        }
        
        if timeSlot.isSplit {
            // Créer deux événements séparés pour les créneaux coupés
            return await createSplitTimeSlotEvents(timeSlot, in: calendar)
        } else {
            // Créer un événement unique pour les créneaux normaux
            return await createSingleTimeSlotEvent(timeSlot, in: calendar)
        }
    }
    
    private func createSingleTimeSlotEvent(_ timeSlot: TimeSlot, in calendar: EKCalendar) async -> Result<Void, CalendarError> {
        return await withCheckedContinuation { continuation in
            let event = EKEvent(eventStore: eventStore)
            let customTitle = StorageService.shared.getEventTitle()
            let showMinutes = StorageService.shared.getShowMinutesInTitle()
            // Titre simple sans horaires pour Apple Calendar
            event.title = timeSlot.simpleEventTitle(customTitle: customTitle, showMinutes: showMinutes)
            event.startDate = timeSlot.fullStartDate
            event.endDate = timeSlot.fullEndDate
            event.calendar = calendar
            event.notes = """
                Créneau de travail
                Semaine: \(timeSlot.weekOffset.displayName)
                Jour: \(timeSlot.weekday.displayName)
                
                Créé automatiquement par Planning Manager
                """
            
            // Ajouter une alarme 30 minutes avant
            let alarm = EKAlarm(relativeOffset: -30 * 60)
            event.addAlarm(alarm)
            
            do {
                try eventStore.save(event, span: .thisEvent)
                continuation.resume(returning: .success(()))
            } catch {
                // Erreur lors de l'ajout de l'événement
                continuation.resume(returning: .failure(.saveFailed))
            }
        }
    }
    
    private func createSplitTimeSlotEvents(_ timeSlot: TimeSlot, in calendar: EKCalendar) async -> Result<Void, CalendarError> {
        guard let secondStart = timeSlot.secondStartTime,
              let secondEnd = timeSlot.secondEndTime else {
            return .failure(.saveFailed)
        }
        
        return await withCheckedContinuation { continuation in
            let customTitle = StorageService.shared.getEventTitle()
            let showMinutes = StorageService.shared.getShowMinutesInTitle()
            
            // Premier événement
            let firstEvent = EKEvent(eventStore: eventStore)
            let baseTitle = showMinutes ? "\(customTitle) (\(timeSlot.calculateBreakMinutes()))" : customTitle
            firstEvent.title = "\(baseTitle) - COUPÈ"
            firstEvent.startDate = timeSlot.fullStartDate
            firstEvent.endDate = timeSlot.fullEndDate
            firstEvent.calendar = calendar
            firstEvent.notes = """
                Créneau de travail (1ère partie)
                Semaine: \(timeSlot.weekOffset.displayName)
                Jour: \(timeSlot.weekday.displayName)
                
                Créé automatiquement par Planning Manager
                """
            
            // Deuxième événement
            let secondEvent = EKEvent(eventStore: eventStore)
            secondEvent.title = "\(baseTitle) - COUPÉ"
            
            // Calculer les dates complètes pour le deuxième créneau
            let calendar_calc = Calendar.current
            let dateComponents = calendar_calc.dateComponents([.year, .month, .day], from: timeSlot.actualDate)
            
            var secondStartComponents = calendar_calc.dateComponents([.hour, .minute], from: secondStart)
            secondStartComponents.year = dateComponents.year
            secondStartComponents.month = dateComponents.month
            secondStartComponents.day = dateComponents.day
            
            var secondEndComponents = calendar_calc.dateComponents([.hour, .minute], from: secondEnd)
            secondEndComponents.year = dateComponents.year
            secondEndComponents.month = dateComponents.month
            secondEndComponents.day = dateComponents.day
            
            secondEvent.startDate = calendar_calc.date(from: secondStartComponents) ?? Date()
            secondEvent.endDate = calendar_calc.date(from: secondEndComponents) ?? Date()
            secondEvent.calendar = calendar
            secondEvent.notes = """
                Créneau de travail (2ème partie)
                Semaine: \(timeSlot.weekOffset.displayName)
                Jour: \(timeSlot.weekday.displayName)
                
                Créé automatiquement par Planning Manager
                """
            
            // Ajouter des alarmes
            let firstAlarm = EKAlarm(relativeOffset: -30 * 60)
            firstEvent.addAlarm(firstAlarm)
            
            let secondAlarm = EKAlarm(relativeOffset: -30 * 60)
            secondEvent.addAlarm(secondAlarm)
            
            do {
                try eventStore.save(firstEvent, span: .thisEvent)
                try eventStore.save(secondEvent, span: .thisEvent)
                continuation.resume(returning: .success(()))
            } catch {
                // Erreur lors de l'ajout des événements coupés
                continuation.resume(returning: .failure(.saveFailed))
            }
        }
    }
    
    func addMultipleTimeSlotsToCalendar(_ timeSlots: [TimeSlot]) async -> Result<Int, CalendarError> {
        guard isAuthorized else {
            return .failure(.notAuthorized)
        }
        
        guard getSelectedCalendar() != nil else {
            return .failure(.noCalendarSelected)
        }
        
        var successCount = 0
        
        for timeSlot in timeSlots {
            let result = await addTimeSlotToCalendar(timeSlot)
            switch result {
            case .success:
                successCount += 1
            case .failure(let error): break
                // Erreur pour le créneau
            }
        }
        
        return .success(successCount)
    }
    
    // MARK: - Nettoyage des événements
    func removeAllPlanningEvents() async -> Result<Int, CalendarError> {
        guard isAuthorized else {
            return .failure(.notAuthorized)
        }
        
        guard let calendar = getSelectedCalendar() else {
            return .failure(.calendarNotFound)
        }
        
        return await withCheckedContinuation { continuation in
            // Chercher tous les événements du calendrier de planning
            let startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
            let endDate = Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date()
            
            let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: [calendar])
            let events = eventStore.events(matching: predicate)
            
            var removedCount = 0
            
            for event in events {
                do {
                    try eventStore.remove(event, span: .thisEvent)
                    removedCount += 1
                } catch {
                    // Erreur lors de la suppression de l'événement
                }
            }
            
            continuation.resume(returning: .success(removedCount))
        }
    }
    
    // MARK: - Utilitaires
    func getPlanningEventsCount() async -> Int {
        guard isAuthorized,
              let calendar = getSelectedCalendar() else {
            return 0
        }
        
        return await withCheckedContinuation { continuation in
            let startDate = Date()
            let endDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()
            
            let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: [calendar])
            let events = eventStore.events(matching: predicate)
            
            continuation.resume(returning: events.count)
        }
    }
    
    func hasConflictingEvents(for timeSlot: TimeSlot) async -> Bool {
        guard isAuthorized else { return false }
        
        return await withCheckedContinuation { continuation in
            let startDate = Calendar.current.startOfDay(for: timeSlot.fullStartDate)
            let endDate = Calendar.current.date(byAdding: .day, value: 1, to: startDate) ?? startDate
            
            let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
            let events = eventStore.events(matching: predicate)
            
            let hasConflict = events.contains { event in
                let eventStart = event.startDate ?? Date()
                let eventEnd = event.endDate ?? Date()
                let slotStart = timeSlot.fullStartDate
                let slotEnd = timeSlot.fullEndDate
                
                return (eventStart < slotEnd && eventEnd > slotStart)
            }
            
            continuation.resume(returning: hasConflict)
        }
    }

    
    // MARK: - Détection de conflits
    func checkExistingConflicts(for timeSlots: [TimeSlot]) async -> [(TimeSlot, String)] {
        guard isAuthorized else { return [] }
        
        var conflicts: [(TimeSlot, String)] = []
        
        // Chercher les événements existants pour chaque créneau
        for timeSlot in timeSlots {
            let startDate = timeSlot.fullStartDate
            let endDate = timeSlot.fullEndDate
            
            // Créer une plage de recherche élargie (toute la journée)
            let calendar = Calendar.current
            let dayStart = calendar.startOfDay(for: startDate)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? startDate
            
            // Chercher les événements existants
            let predicate = eventStore.predicateForEvents(
                withStart: dayStart,
                end: dayEnd,
                calendars: nil // Chercher dans tous les calendriers
            )
            
            let existingEvents = eventStore.events(matching: predicate)
            
            // Vérifier les conflits
            for event in existingEvents {
                // Ignorer les événements toute la journée
                guard !event.isAllDay else { continue }
                
                // Vérifier si les horaires se chevauchent
                if event.startDate < endDate && event.endDate > startDate {
                    let timeFormatter = DateFormatter()
                    timeFormatter.timeStyle = .short
                    
                    let conflictMessage = """
                    Conflit avec "\(event.title ?? "Événement")"
                    (\(timeFormatter.string(from: event.startDate)) - \(timeFormatter.string(from: event.endDate)))
                    """
                    
                    conflicts.append((timeSlot, conflictMessage))
                    break // Un conflit suffit pour ce créneau
                }
            }
            
            // Pour les créneaux split, vérifier aussi le second créneau
            if timeSlot.isSplit,
               let secondStart = timeSlot.secondStartTime,
               let secondEnd = timeSlot.secondEndTime {
                
                // Calculer les dates complètes du second créneau
                let dateComponents = calendar.dateComponents([.year, .month, .day], from: timeSlot.actualDate)
                let secondStartComponents = calendar.dateComponents([.hour, .minute], from: secondStart)
                let secondEndComponents = calendar.dateComponents([.hour, .minute], from: secondEnd)
                
                var fullSecondStart = DateComponents()
                fullSecondStart.year = dateComponents.year
                fullSecondStart.month = dateComponents.month
                fullSecondStart.day = dateComponents.day
                fullSecondStart.hour = secondStartComponents.hour
                fullSecondStart.minute = secondStartComponents.minute
                
                var fullSecondEnd = DateComponents()
                fullSecondEnd.year = dateComponents.year
                fullSecondEnd.month = dateComponents.month
                fullSecondEnd.day = dateComponents.day
                fullSecondEnd.hour = secondEndComponents.hour
                fullSecondEnd.minute = secondEndComponents.minute
                
                guard let secondStartDate = calendar.date(from: fullSecondStart),
                      let secondEndDate = calendar.date(from: fullSecondEnd) else { continue }
                
                // Vérifier les conflits pour le second créneau
                for event in existingEvents {
                    guard !event.isAllDay else { continue }
                    
                    if event.startDate < secondEndDate && event.endDate > secondStartDate {
                        let timeFormatter = DateFormatter()
                        timeFormatter.timeStyle = .short
                        
                        let conflictMessage = """
                        Conflit (2ème partie) avec "\(event.title ?? "Événement")"
                        (\(timeFormatter.string(from: event.startDate)) - \(timeFormatter.string(from: event.endDate)))
                        """
                        
                        // Vérifier si ce créneau n'est pas déjà en conflit
                        if !conflicts.contains(where: { $0.0.id == timeSlot.id }) {
                            conflicts.append((timeSlot, conflictMessage))
                        }
                        break
                    }
                }
            }
        }
        
        return conflicts
    }
}

// MARK: - Erreurs du calendrier
enum CalendarError: Error, LocalizedError {
    case notAuthorized
    case calendarNotFound
    case noCalendarSelected
    case saveFailed
    case removeFailed
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "L'accès au calendrier n'est pas autorisé"
        case .calendarNotFound:
            return "Impossible de créer ou trouver le calendrier"
        case .noCalendarSelected:
            return "Aucun calendrier sélectionné. Veuillez choisir un calendrier dans les Paramètres."
        case .saveFailed:
            return "Erreur lors de l'enregistrement de l'événement"
        case .removeFailed:
            return "Erreur lors de la suppression de l'événement"
        }
    }
}
