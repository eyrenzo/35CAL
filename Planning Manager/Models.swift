//
//  Models.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import Foundation
import SwiftUI

// MARK: - Semaine relative
enum WeekOffset: Int, CaseIterable, Codable {
    case current = 0    // S
    case plusOne = 1    // S+1
    case plusTwo = 2    // S+2
    case plusThree = 3  // S+3
    
    var displayName: String {
        switch self {
        case .current: return "S (Cette semaine)"
        case .plusOne: return "S+1"
        case .plusTwo: return "S+2"
        case .plusThree: return "S+3"
        }
    }
    
    var shortName: String {
        switch self {
        case .current: return "S"
        case .plusOne: return "S+1"
        case .plusTwo: return "S+2"
        case .plusThree: return "S+3"
        }
    }
}

// MARK: - Jour de la semaine
enum Weekday: Int, CaseIterable, Codable {
    case monday = 1, tuesday, wednesday, thursday, friday, saturday, sunday
    
    var displayName: String {
        switch self {
        case .monday: return "Lundi"
        case .tuesday: return "Mardi"
        case .wednesday: return "Mercredi"
        case .thursday: return "Jeudi"
        case .friday: return "Vendredi"
        case .saturday: return "Samedi"
        case .sunday: return "Dimanche"
        }
    }
    
    var shortName: String {
        switch self {
        case .monday: return "Lun"
        case .tuesday: return "Mar"
        case .wednesday: return "Mer"
        case .thursday: return "Jeu"
        case .friday: return "Ven"
        case .saturday: return "Sam"
        case .sunday: return "Dim"
        }
    }
}

// MARK: - Créneau horaire
struct TimeSlot: Identifiable, Codable {
    let id: UUID
    let weekOffset: WeekOffset
    let weekday: Weekday
    let startTime: Date
    let endTime: Date
    let secondStartTime: Date?  // Pour les coupés
    let secondEndTime: Date?    // Pour les coupés
    let isSplit: Bool           // Indique si c'est un créneau coupé
    let createdAt: Date
    
    init(weekOffset: WeekOffset, weekday: Weekday, startTime: Date, endTime: Date, secondStartTime: Date? = nil, secondEndTime: Date? = nil) {
        self.id = UUID()
        self.weekOffset = weekOffset
        self.weekday = weekday
        self.startTime = startTime
        self.endTime = endTime
        self.secondStartTime = secondStartTime
        self.secondEndTime = secondEndTime
        self.isSplit = secondStartTime != nil && secondEndTime != nil
        self.createdAt = Date()
    }
    
    // MARK: - Codable conformance
    private enum CodingKeys: String, CodingKey {
        case id, weekOffset, weekday, startTime, endTime, secondStartTime, secondEndTime, isSplit, createdAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        weekOffset = try container.decode(WeekOffset.self, forKey: .weekOffset)
        weekday = try container.decode(Weekday.self, forKey: .weekday)
        startTime = try container.decode(Date.self, forKey: .startTime)
        endTime = try container.decode(Date.self, forKey: .endTime)
        secondStartTime = try container.decodeIfPresent(Date.self, forKey: .secondStartTime)
        secondEndTime = try container.decodeIfPresent(Date.self, forKey: .secondEndTime)
        isSplit = try container.decodeIfPresent(Bool.self, forKey: .isSplit) ?? false
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(weekOffset, forKey: .weekOffset)
        try container.encode(weekday, forKey: .weekday)
        try container.encode(startTime, forKey: .startTime)
        try container.encode(endTime, forKey: .endTime)
        try container.encodeIfPresent(secondStartTime, forKey: .secondStartTime)
        try container.encodeIfPresent(secondEndTime, forKey: .secondEndTime)
        try container.encode(isSplit, forKey: .isSplit)
        try container.encode(createdAt, forKey: .createdAt)
    }
    
    // Calcule la date réelle du créneau
    var actualDate: Date {
        let calendar = Calendar.current
        let today = Date()
        
        // Trouve le lundi de cette semaine
        let mondayThisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        
        // Ajoute les semaines selon l'offset
        guard let targetWeek = calendar.date(byAdding: .weekOfYear, value: weekOffset.rawValue, to: mondayThisWeek) else {
            return today
        }
        
        // Ajoute les jours selon le jour de la semaine (lundi = 0 jours)
        let daysToAdd = weekday.rawValue - 1
        guard let targetDate = calendar.date(byAdding: .day, value: daysToAdd, to: targetWeek) else {
            return today
        }
        
        return targetDate
    }
    
    // Titre pour l'événement calendrier (avec horaires) - utilisé dans l'app
    func eventTitle(customTitle: String = "Travail Lidl", showMinutes: Bool = false) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        
        let start = timeFormatter.string(from: startTime)
        let end = timeFormatter.string(from: endTime)
        
        var baseTitle = customTitle
        
        // Ajouter les minutes de pause si demandé
        if showMinutes {
            let breakMinutes = calculateBreakMinutes()
            baseTitle = "\(customTitle) (\(breakMinutes))"
        }
        
        if isSplit, let secondStart = secondStartTime, let secondEnd = secondEndTime {
            let secondStartStr = timeFormatter.string(from: secondStart)
            let secondEndStr = timeFormatter.string(from: secondEnd)
            return "\(baseTitle) (\(start)-\(end) • \(secondStartStr)-\(secondEndStr))"
        } else {
            return "\(baseTitle) (\(start)-\(end))"
        }
    }
    
    // Titre simple pour Apple Calendar (sans horaires)
    func simpleEventTitle(customTitle: String = "Travail Lidl", showMinutes: Bool = false) -> String {
        if showMinutes {
            let breakMinutes = calculateBreakMinutes()
            return "\(customTitle) (\(breakMinutes))"
        } else {
            return customTitle
        }
    }
    
    // Calcul des minutes de pause selon la formule [durée en minutes / 20]
    func calculateBreakMinutes() -> Int {
        let calendar = Calendar.current
        let startComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: endTime)
        
        guard let startHour = startComponents.hour, let startMinute = startComponents.minute,
              let endHour = endComponents.hour, let endMinute = endComponents.minute else {
            return 0
        }
        
        let startTotalMinutes = startHour * 60 + startMinute
        let endTotalMinutes = endHour * 60 + endMinute
        let durationMinutes = endTotalMinutes - startTotalMinutes
        
        // Ajouter la durée du second créneau si split
        var totalDuration = durationMinutes
        if isSplit, let secondStart = secondStartTime, let secondEnd = secondEndTime {
            let secondStartComponents = calendar.dateComponents([.hour, .minute], from: secondStart)
            let secondEndComponents = calendar.dateComponents([.hour, .minute], from: secondEnd)
            
            if let secondStartHour = secondStartComponents.hour, let secondStartMinute = secondStartComponents.minute,
               let secondEndHour = secondEndComponents.hour, let secondEndMinute = secondEndComponents.minute {
                let secondStartTotalMinutes = secondStartHour * 60 + secondStartMinute
                let secondEndTotalMinutes = secondEndHour * 60 + secondEndMinute
                totalDuration += (secondEndTotalMinutes - secondStartTotalMinutes)
            }
        }
        
        return max(0, totalDuration / 20) // Formule : [durée en minutes / 20]
    }
    
    // Date de début complète (date + heure)
    var fullStartDate: Date {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: actualDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        
        var components = DateComponents()
        components.year = dateComponents.year
        components.month = dateComponents.month
        components.day = dateComponents.day
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute
        
        return calendar.date(from: components) ?? Date()
    }
    
    // Date de fin complète (date + heure)
    var fullEndDate: Date {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: actualDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: endTime)
        
        var components = DateComponents()
        components.year = dateComponents.year
        components.month = dateComponents.month
        components.day = dateComponents.day
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute
        
        return calendar.date(from: components) ?? Date()
    }
}

// MARK: - Preset horaire
struct WorkPreset: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let startTime: Date
    let endTime: Date
    let createdAt: Date
    
    // Support des créneaux coupés
    let isSplit: Bool
    let secondStartTime: Date?
    let secondEndTime: Date?
    
    init(name: String, startTime: Date, endTime: Date, isSplit: Bool = false, secondStartTime: Date? = nil, secondEndTime: Date? = nil) {
        self.id = UUID()
        self.name = name
        self.startTime = startTime
        self.endTime = endTime
        self.createdAt = Date()
        self.isSplit = isSplit
        self.secondStartTime = secondStartTime
        self.secondEndTime = secondEndTime
    }
    
    // MARK: - Equatable
    static func == (lhs: WorkPreset, rhs: WorkPreset) -> Bool {
        return lhs.id == rhs.id
    }
    
    // Presets par défaut
    static let defaultPresets: [WorkPreset] = [
        WorkPreset(
            name: "Matin Lidl",
            startTime: Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date()
        ),
        WorkPreset(
            name: "Après-midi Lidl",
            startTime: Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(hour: 20, minute: 0)) ?? Date()
        ),
        WorkPreset(
            name: "Journée complète",
            startTime: Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(hour: 17, minute: 0)) ?? Date()
        ),
        WorkPreset(
            name: "Coupé Lidl",
            startTime: Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date(),
            isSplit: true,
            secondStartTime: Calendar.current.date(from: DateComponents(hour: 13, minute: 30)) ?? Date(),
            secondEndTime: Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date()
        )
    ]
}

// MARK: - Paramètres de notification
enum NotificationWeekday: Int, CaseIterable, Codable {
    case monday = 2, tuesday = 3, wednesday = 4, thursday = 5, friday = 6, saturday = 7, sunday = 1
    
    var displayName: String {
        switch self {
        case .monday: return "Lundi"
        case .tuesday: return "Mardi"
        case .wednesday: return "Mercredi"
        case .thursday: return "Jeudi"
        case .friday: return "Vendredi"
        case .saturday: return "Samedi"
        case .sunday: return "Dimanche"
        }
    }
}

enum NotificationFrequency: Int, CaseIterable, Codable {
    case weekly = 1
    case biweekly = 2
    case monthly = 4
    
    var displayName: String {
        switch self {
        case .weekly: return "Chaque semaine"
        case .biweekly: return "Toutes les 2 semaines"
        case .monthly: return "Chaque mois"
        }
    }
}

struct NotificationSettings: Codable {
    var isEnabled: Bool
    var weekday: NotificationWeekday
    var hour: Int
    var minute: Int
    var frequency: NotificationFrequency
    
    init() {
        self.isEnabled = true
        self.weekday = .monday
        self.hour = 8
        self.minute = 0
        self.frequency = .weekly
    }
}

// MARK: - État de l'application
struct AppState: Codable {
    var pendingTimeSlots: [TimeSlot]
    var lastUpdateDate: Date?
    var customPresets: [WorkPreset]
    var isCalendarAuthorized: Bool
    var eventTitle: String
    var showMinutesInTitle: Bool
    var notificationSettings: NotificationSettings
    var selectedCalendarId: String?
    var selectedTheme: ColorTheme
    
    init() {
        self.pendingTimeSlots = []
        self.lastUpdateDate = nil
        self.customPresets = []
        self.isCalendarAuthorized = false
        self.eventTitle = "Travail Lidl"
        self.showMinutesInTitle = false
        self.notificationSettings = NotificationSettings()
        self.selectedCalendarId = nil
        self.selectedTheme = .classic
    }
}

// MARK: - Color Themes
enum ColorTheme: String, CaseIterable, Codable {
    case classic = "classic"
    case nature = "nature" 
    case sunset = "sunset"
    case ocean = "ocean"
    case fire = "fire"
    case monochrome = "monochrome"
    
    var displayName: String {
        switch self {
        case .classic: return "Classique"
        case .nature: return "Nature"
        case .sunset: return "Coucher de soleil"
        case .ocean: return "Océan"
        case .fire: return "Feu"
        case .monochrome: return "Monochrome"
        }
    }
    
    var colors: [Color] {
        switch self {
        case .classic:
            return [Color(red: 0.0, green: 0.48, blue: 0.8), .purple, .pink, .orange] // Bleu assombri
        case .nature:
            return [.green, .mint, .teal, .cyan]
        case .sunset:
            return [.orange, .red, .pink, .purple]
        case .ocean:
            return [Color(red: 0.0, green: 0.48, blue: 0.8), .cyan, .teal, .mint] // Bleu assombri
        case .fire:
            return [.red, .orange, .yellow, .pink]
        case .monochrome:
            return [Color.primary, Color.secondary, Color(white: 0.3), Color(white: 0.6)]
        }
    }
    
    var emoji: String {
        switch self {
        case .classic: return "🎨"
        case .nature: return "🌿"
        case .sunset: return "🌅"
        case .ocean: return "🌊"
        case .fire: return "🔥"
        case .monochrome: return "⚫"
        }
    }
}