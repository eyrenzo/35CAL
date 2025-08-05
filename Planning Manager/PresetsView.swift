//
//  PresetsView.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI

struct PresetsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storageService = StorageService.shared
    
    @State private var showingAddPreset = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var presetToDelete: WorkPreset?
    
    var body: some View {
        NavigationView {
            List {
                ForEach(storageService.getAllPresets()) { preset in
                    PresetListRowView(preset: preset) {
                        presetToDelete = preset
                        showingAlert = true
                    }
                }
                .onDelete(perform: deletePresets)
            }
            .navigationTitle("Presets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ajouter") {
                        showingAddPreset = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddPreset) {
            AddPresetView()
        }
        .alert("Supprimer le preset", isPresented: $showingAlert) {
            Button("Supprimer", role: .destructive) {
                if let preset = presetToDelete {
                    storageService.removeCustomPreset(preset)
                }
                presetToDelete = nil
            }
            Button("Annuler", role: .cancel) {
                presetToDelete = nil
            }
        } message: {
            Text("Êtes-vous sûr de vouloir supprimer le preset \"\(presetToDelete?.name ?? "")\" ?")
        }
    }
    
    private func deletePresets(offsets: IndexSet) {
        let presets = storageService.getAllPresets()
        for index in offsets {
            storageService.removeCustomPreset(presets[index])
        }
    }
}

// MARK: - Preset List Row View
struct PresetListRowView: View {
    let preset: WorkPreset
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(preset.name)
                    .font(.headline)
                
                Spacer()
                
                if isDefaultPreset {
                    Text("Défaut")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text("Horaires")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            if preset.isSplit {
                                Text("COUPÉ")
                                    .font(.caption2)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Color.orange.opacity(0.2))
                                    .foregroundColor(.orange)
                                    .cornerRadius(3)
                            }
                        }
                        
                        Text("\(formatTime(preset.startTime)) - \(formatTime(preset.endTime))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        if preset.isSplit, let secondStart = preset.secondStartTime, let secondEnd = preset.secondEndTime {
                            Text("\(formatTime(secondStart)) - \(formatTime(secondEnd))")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Durée")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(formatDuration())
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            if !isDefaultPreset {
                Button("Supprimer", role: .destructive) {
                    onDelete()
                }
            }
        }
    }
    
    private var isDefaultPreset: Bool {
        WorkPreset.defaultPresets.contains { $0.name == preset.name }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDuration() -> String {
        let firstInterval = preset.endTime.timeIntervalSince(preset.startTime)
        
        if preset.isSplit, let secondStart = preset.secondStartTime, let secondEnd = preset.secondEndTime {
            let secondInterval = secondEnd.timeIntervalSince(secondStart)
            let totalInterval = firstInterval + secondInterval
            
            let hours = Int(totalInterval) / 3600
            let minutes = (Int(totalInterval) % 3600) / 60
            
            if minutes == 0 {
                return "\(hours)h"
            } else {
                return "\(hours)h\(minutes < 10 ? "0" : "")\(minutes)"
            }
        } else {
            let hours = Int(firstInterval) / 3600
            let minutes = (Int(firstInterval) % 3600) / 60
            
            if minutes == 0 {
                return "\(hours)h"
            } else {
                return "\(hours)h\(minutes < 10 ? "0" : "")\(minutes)"
            }
        }
    }
}

// MARK: - Add Preset View
struct AddPresetView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storageService = StorageService.shared
    
    @State private var name = ""
    @State private var startTime = Calendar.current.date(from: DateComponents(hour: 6, minute: 0)) ?? Date()
    @State private var endTime = Calendar.current.date(from: DateComponents(hour: 13, minute: 0)) ?? Date()
    @State private var isSplit = false
    @State private var secondStartTime = Calendar.current.date(from: DateComponents(hour: 14, minute: 0)) ?? Date()
    @State private var secondEndTime = Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date()
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Nom du preset", text: $name)
                        .textFieldStyle(.roundedBorder)
                } header: {
                    Text("Informations")
                }
                
                Section {
                    Toggle("Créneau coupé", isOn: $isSplit)
                        .toggleStyle(SwitchToggleStyle(tint: .orange))
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text(isSplit ? "Premier créneau" : "Horaires")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        DatePicker("Heure de début", selection: $startTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                        
                        DatePicker("Heure de fin", selection: $endTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                            .foregroundColor(isValidTimeRange ? .primary : .red)
                        
                        if isSplit {
                            Divider()
                            
                            Text("Deuxième créneau")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            DatePicker("Heure de début", selection: $secondStartTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.compact)
                            
                            DatePicker("Heure de fin", selection: $secondEndTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.compact)
                                .foregroundColor(isValidSecondTimeRange ? .primary : .red)
                        }
                    }
                    
                    if !isValidTimeRange {
                        Text("L'heure de fin doit être après l'heure de début")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    if isSplit && !isValidSecondTimeRange {
                        Text("L'heure de fin du deuxième créneau doit être après l'heure de début")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    if isSplit && !isValidSplitGap {
                        Text("Il doit y avoir un écart entre les deux créneaux")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("Configuration")
                } footer: {
                    if isValidConfiguration {
                        Text("Durée totale: \(formatTotalDuration())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Aperçu:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(previewText)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Aperçu")
                }
            }
            .navigationTitle("Nouveau preset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Enregistrer") {
                        savePreset()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
        .alert("Nouveau preset", isPresented: $showingAlert) {
            Button("OK") {
                if alertMessage.contains("succès") {
                    dismiss()
                }
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var isValidTimeRange: Bool {
        endTime > startTime
    }
    
    private var isValidSecondTimeRange: Bool {
        secondEndTime > secondStartTime
    }
    
    private var isValidSplitGap: Bool {
        guard isSplit else { return true }
        return secondStartTime > endTime
    }
    
    private var isValidConfiguration: Bool {
        if isSplit {
            return isValidTimeRange && isValidSecondTimeRange && isValidSplitGap
        } else {
            return isValidTimeRange
        }
    }
    
    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && isValidConfiguration
    }
    
    private var previewText: String {
        guard canSave else { return "Veuillez remplir tous les champs" }
        
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        
        let start = timeFormatter.string(from: startTime)
        let end = timeFormatter.string(from: endTime)
        
        if isSplit {
            let secondStart = timeFormatter.string(from: secondStartTime)
            let secondEnd = timeFormatter.string(from: secondEndTime)
            return "\(name): \(start) - \(end) + \(secondStart) - \(secondEnd) (Coupé)"
        } else {
            return "\(name): \(start) - \(end)"
        }
    }
    
    private func formatDuration() -> String {
        let interval = endTime.timeIntervalSince(startTime)
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if minutes == 0 {
            return "\(hours)h"
        } else {
            return "\(hours)h\(minutes < 10 ? "0" : "")\(minutes)"
        }
    }
    
    private func formatTotalDuration() -> String {
        let firstInterval = endTime.timeIntervalSince(startTime)
        let secondInterval = isSplit ? secondEndTime.timeIntervalSince(secondStartTime) : 0
        let totalInterval = firstInterval + secondInterval
        
        let hours = Int(totalInterval) / 3600
        let minutes = (Int(totalInterval) % 3600) / 60
        
        if minutes == 0 {
            return "\(hours)h"
        } else {
            return "\(hours)h\(minutes < 10 ? "0" : "")\(minutes)"
        }
    }
    
    private func savePreset() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Vérifier si le nom existe déjà
        let existingPresets = storageService.getAllPresets()
        if existingPresets.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
            alertMessage = "Un preset avec ce nom existe déjà."
            showingAlert = true
            return
        }
        
        let newPreset = WorkPreset(
            name: trimmedName,
            startTime: startTime,
            endTime: endTime,
            isSplit: isSplit,
            secondStartTime: isSplit ? secondStartTime : nil,
            secondEndTime: isSplit ? secondEndTime : nil
        )
        
        storageService.addCustomPreset(newPreset)
        
        // Feedback haptique
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        alertMessage = "Preset \"\(trimmedName)\" enregistré avec succès !"
        showingAlert = true
    }
}

#Preview {
    PresetsView()
}