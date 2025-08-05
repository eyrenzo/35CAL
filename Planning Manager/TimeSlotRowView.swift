//
//  TimeSlotRowView.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI

struct TimeSlotRowView: View {
    let timeSlot: TimeSlot
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // En-tête avec semaine et jour
            HStack {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .font(.caption)
                    
                    Text("\(timeSlot.weekOffset.shortName) • \(timeSlot.weekday.displayName)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                Text(formatDate(timeSlot.actualDate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Horaires et durée
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.green)
                        .font(.caption)
                    
                    if timeSlot.isSplit {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(formatTime(timeSlot.startTime))-\(formatTime(timeSlot.endTime))")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            if let secondStart = timeSlot.secondStartTime, let secondEnd = timeSlot.secondEndTime {
                                Text("\(formatTime(secondStart))-\(formatTime(secondEnd))")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                        }
                    } else {
                        Text("\(formatTime(timeSlot.startTime))-\(formatTime(timeSlot.endTime))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Durée: \(formatDuration())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if timeSlot.isSplit {
                            Text("Coupé")
                                .font(.caption)
                                .foregroundColor(.purple)
                                .fontWeight(.medium)
                        }
                    }
                }
            }
            
            // Indicateur de conflit si nécessaire
            if hasConflict {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                    
                    Text("Conflit détecté")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .contextMenu {
            Button("Supprimer", role: .destructive) {
                onDelete()
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button("Supprimer", role: .destructive) {
                onDelete()
            }
        }
    }
    
    private var hasConflict: Bool {
        let storageService = StorageService.shared
        let conflicts = storageService.getTimeConflicts()
        
        return conflicts.contains { conflict in
            conflict.0.id == timeSlot.id || conflict.1.id == timeSlot.id
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM"
        return formatter.string(from: date)
    }
    
    private func formatDuration() -> String {
        let firstInterval = timeSlot.endTime.timeIntervalSince(timeSlot.startTime)
        var totalInterval = firstInterval
        
        if timeSlot.isSplit, let secondStart = timeSlot.secondStartTime, let secondEnd = timeSlot.secondEndTime {
            let secondInterval = secondEnd.timeIntervalSince(secondStart)
            totalInterval += secondInterval
        }
        
        let hours = Int(totalInterval) / 3600
        let minutes = (Int(totalInterval) % 3600) / 60
        
        if minutes == 0 {
            return "\(hours)h"
        } else {
            return "\(hours)h\(minutes < 10 ? "0" : "")\(minutes)"
        }
    }
}

#Preview {
    TimeSlotRowView(
        timeSlot: TimeSlot(
            weekOffset: .current,
            weekday: .monday,
            startTime: Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date(),
            endTime: Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date()
        )
    ) {
        // Action de suppression
    }
    .padding()
}