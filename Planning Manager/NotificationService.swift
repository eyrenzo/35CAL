//
//  NotificationService.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import Foundation
import UserNotifications
import UIKit

// MARK: - Service de notifications
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var isAuthorized: Bool = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    private let center = UNUserNotificationCenter.current()
    private let mondayReminderIdentifier = "monday_planning_reminder"
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Gestion des autorisations
    func checkAuthorizationStatus() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.authorizationStatus = settings.authorizationStatus
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestNotificationPermission() async -> Bool {
        return await withCheckedContinuation { continuation in
            center.requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] granted, error in
                DispatchQueue.main.async {
                    self?.isAuthorized = granted && error == nil
                    self?.checkAuthorizationStatus()
                    continuation.resume(returning: granted && error == nil)
                }
            }
        }
    }
    
    // MARK: - Notification du lundi matin
    func scheduleMondayReminder() async -> Bool {
        guard isAuthorized else { return false }
        
        // Supprimer l'ancienne notification
        center.removePendingNotificationRequests(withIdentifiers: [mondayReminderIdentifier])
        
        // Créer le contenu de la notification
        let content = UNMutableNotificationContent()
        content.title = "Planning Manager"
        content.body = "N'oubliez pas de mettre à jour votre planning de travail pour les prochaines semaines !"
        content.sound = .default
        content.badge = 1
        
        // Configurer pour chaque lundi à 8h00
        var dateComponents = DateComponents()
        dateComponents.weekday = 2 // Lundi
        dateComponents.hour = 8
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        // Créer la demande de notification
        let request = UNNotificationRequest(
            identifier: mondayReminderIdentifier,
            content: content,
            trigger: trigger
        )
        
        return await withCheckedContinuation { continuation in
            center.add(request) { error in
                continuation.resume(returning: error == nil)
            }
        }
    }
    
    func cancelMondayReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [mondayReminderIdentifier])
    }
    
    // MARK: - Notifications de rappel de travail
    func scheduleWorkReminders(for timeSlots: [TimeSlot]) async -> Int {
        guard isAuthorized else { return 0 }
        
        // Supprimer les anciennes notifications de travail
        let workIdentifiers = timeSlots.map { "work_reminder_\($0.id)" }
        center.removePendingNotificationRequests(withIdentifiers: workIdentifiers)
        
        var scheduledCount = 0
        
        for timeSlot in timeSlots {
            let success = await scheduleWorkReminder(for: timeSlot)
            if success {
                scheduledCount += 1
            }
        }
        
        return scheduledCount
    }
    
    private func scheduleWorkReminder(for timeSlot: TimeSlot) async -> Bool {
        let identifier = "work_reminder_\(timeSlot.id)"
        
        // Notification 30 minutes avant le début du travail
        let reminderDate = Calendar.current.date(byAdding: .minute, value: -30, to: timeSlot.fullStartDate)
        guard let reminderDate = reminderDate, reminderDate > Date() else {
            return false // Ne pas programmer de notification dans le passé
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Travail dans 30 minutes"
        content.body = "Votre créneau Lidl commence à \(formatTime(timeSlot.startTime))"
        content.sound = .default
        content.categoryIdentifier = "WORK_REMINDER"
        
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        return await withCheckedContinuation { continuation in
            center.add(request) { error in
                continuation.resume(returning: error == nil)
            }
        }
    }
    
    // MARK: - Notifications de fin de shift
    func scheduleEndOfShiftReminders(for timeSlots: [TimeSlot]) async -> Int {
        guard isAuthorized else { return 0 }
        
        var scheduledCount = 0
        
        for timeSlot in timeSlots {
            let success = await scheduleEndOfShiftReminder(for: timeSlot)
            if success {
                scheduledCount += 1
            }
        }
        
        return scheduledCount
    }
    
    private func scheduleEndOfShiftReminder(for timeSlot: TimeSlot) async -> Bool {
        let identifier = "end_shift_reminder_\(timeSlot.id)"
        
        // Notification 15 minutes avant la fin du travail
        let reminderDate = Calendar.current.date(byAdding: .minute, value: -15, to: timeSlot.fullEndDate)
        guard let reminderDate = reminderDate, reminderDate > Date() else {
            return false
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Fin de shift dans 15 minutes"
        content.body = "Votre créneau Lidl se termine à \(formatTime(timeSlot.endTime))"
        content.sound = .default
        content.categoryIdentifier = "END_SHIFT_REMINDER"
        
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        return await withCheckedContinuation { continuation in
            center.add(request) { error in
                continuation.resume(returning: error == nil)
            }
        }
    }
    
    // MARK: - Notification de planning incomplet
    func scheduleIncompletePlanningReminder() async -> Bool {
        guard isAuthorized else { return false }
        
        let identifier = "incomplete_planning_reminder"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        
        // Notification dans 3 jours si le planning n'est pas complet
        let reminderDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())
        guard let reminderDate = reminderDate else { return false }
        
        let content = UNMutableNotificationContent()
        content.title = "Planning incomplet"
        content.body = "Votre planning de travail semble incomplet. Pensez à ajouter vos prochains créneaux !"
        content.sound = .default
        
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        return await withCheckedContinuation { continuation in
            center.add(request) { error in
                continuation.resume(returning: error == nil)
            }
        }
    }
    
    // MARK: - Gestion des notifications
    func clearAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
        
        // Reset du badge
        if #available(iOS 17.0, *) {
            center.setBadgeCount(0) { error in
                if let error = error {
                    // Erreur lors du reset du badge
                }
            }
        } else {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
    
    func getPendingNotificationsCount() async -> Int {
        return await withCheckedContinuation { continuation in
            center.getPendingNotificationRequests { requests in
                continuation.resume(returning: requests.count)
            }
        }
    }
    
    func getDeliveredNotificationsCount() async -> Int {
        return await withCheckedContinuation { continuation in
            center.getDeliveredNotifications { notifications in
                continuation.resume(returning: notifications.count)
            }
        }
    }
    
    // MARK: - Utilitaires
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
    
    func setupNotificationCategories() {
        // Actions pour les notifications de travail
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_ACTION",
            title: "Reporter (10 min)",
            options: []
        )
        
        let okAction = UNNotificationAction(
            identifier: "OK_ACTION",
            title: "OK",
            options: []
        )
        
        let workReminderCategory = UNNotificationCategory(
            identifier: "WORK_REMINDER",
            actions: [snoozeAction, okAction],
            intentIdentifiers: [],
            options: []
        )
        
        let endShiftReminderCategory = UNNotificationCategory(
            identifier: "END_SHIFT_REMINDER",
            actions: [okAction],
            intentIdentifiers: [],
            options: []
        )
        
        center.setNotificationCategories([workReminderCategory, endShiftReminderCategory])
    }
    
    // Gestion des actions de notification
    func handleNotificationAction(_ actionIdentifier: String, for notification: UNNotification) {
        switch actionIdentifier {
        case "SNOOZE_ACTION":
            // Reporter la notification de 10 minutes
            snoozeNotification(notification)
        case "OK_ACTION":
            // Marquer comme lu
            break
        default:
            break
        }
    }
    
    private func snoozeNotification(_ notification: UNNotification) {
        let content = notification.request.content.mutableCopy() as! UNMutableNotificationContent
        content.title = "Rappel reporté: " + content.title
        
        let snoozeDate = Calendar.current.date(byAdding: .minute, value: 10, to: Date()) ?? Date()
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: snoozeDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "snoozed_\(notification.request.identifier)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                // Erreur lors du report de notification
            }
        }
    }
    
    // MARK: - Notifications personnalisées
    func scheduleCustomReminder(settings: NotificationSettings) async -> Bool {
        guard settings.isEnabled else { return true }
        
        // Demander la permission si nécessaire
        let hasPermission = await requestNotificationPermission()
        guard hasPermission else { return false }
        
        // Supprimer les notifications existantes
        clearAllNotifications()
        
        let center = UNUserNotificationCenter.current()
        
        // Créer le contenu de la notification
        let content = UNMutableNotificationContent()
        content.title = "⏰ Rappel Planning"
        content.body = "Il est temps de mettre à jour votre planning de travail !"
        content.sound = .default
        content.categoryIdentifier = "PLANNING_REMINDER"
        
        // Calculer la prochaine date de notification
        guard let nextDate = calculateNextNotificationDate(settings: settings) else {
            return false
        }
        
        // Programmer une seule notification récurrente
        let dateComponents = Calendar.current.dateComponents(
            [.weekday, .hour, .minute], 
            from: nextDate
        )
        
        // Créer un trigger récurrent selon la fréquence
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents, 
            repeats: true // Une seule notification récurrente
        )
        
        let request = UNNotificationRequest(
            identifier: "planning_reminder_recurring",
            content: content,
            trigger: trigger
        )
        
        // Ajouter la notification récurrente
        do {
            try await center.add(request)
            // Notification récurrente programmée avec succès
            return true
        } catch {
            // Erreur lors de la programmation de la notification récurrente
            return false
        }
    }
    
    private func calculateNextNotificationDate(settings: NotificationSettings) -> Date? {
        let calendar = Calendar.current
        let now = Date()
        
        // Créer une date pour le jour et l'heure souhaités cette semaine
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        components.weekday = settings.weekday.rawValue
        components.hour = settings.hour
        components.minute = settings.minute
        components.second = 0
        
        guard let thisWeekDate = calendar.date(from: components) else { return nil }
        
        // Si la date est déjà passée cette semaine, programmer pour la semaine suivante
        if thisWeekDate <= now {
            return calendar.date(
                byAdding: .weekOfYear, 
                value: settings.frequency.rawValue, 
                to: thisWeekDate
            )
        } else {
            return thisWeekDate
        }
    }
}