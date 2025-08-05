# Planning Manager - Application iOS

Une application iOS native développée en Swift/SwiftUI pour gérer facilement votre planning de travail chez Lidl et l'intégrer automatiquement avec le calendrier Apple.

## 🎯 Fonctionnalités

### Gestion du planning
- **Création rapide de créneaux** : Workflow simple pour ajouter des créneaux de travail
- **Presets personnalisables** : Enregistrez vos horaires fréquents (ex: "Matin Lidl" 06:00-13:00)
- **Planification sur 4 semaines** : S (cette semaine), S+1, S+2, S+3
- **Gestion des pauses** : Ajout optionnel de minutes de pause dans le titre

### Intégration système
- **Synchronisation calendrier Apple** : Enregistrement automatique dans un calendrier dédié "Planning Lidl"
- **Notifications intelligentes** : 
  - Rappel automatique chaque lundi matin à 8h00 pour mettre à jour le planning
  - Alertes 30 minutes avant le début des créneaux
  - Notifications 15 minutes avant la fin des créneaux
- **Détection de conflits** : Vérification automatique des chevauchements d'horaires

### Interface utilisateur
- **Design iOS natif** : Interface SwiftUI moderne et intuitive
- **Statistiques en temps réel** : Nombre de créneaux, couverture du planning, statut des autorisations
- **Gestion des données** : Stockage local sécurisé, options de nettoyage

## 📱 Captures d'écran

### Écran principal
- Statut du planning avec date de dernière mise à jour
- Boutons d'action principaux (Nouveau créneau, Presets, Enregistrer)
- Liste des créneaux en attente avec prévisualisation
- Indicateurs visuels des conflits et autorisations

### Création de créneaux
1. **Sélection de la semaine** : S, S+1, S+2, S+3 avec plages de dates
2. **Choix du jour** : Interface en grille pour sélection rapide
3. **Configuration horaire** : Sélecteurs d'heure intuitifs avec validation
4. **Pause optionnelle** : Roue de sélection pour les minutes de pause
5. **Prévisualisation** : Aperçu en temps réel du créneau créé

## 🔧 Configuration technique

### Prérequis
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

### Permissions requises
- **Calendrier** (`NSCalendarsUsageDescription`) : Pour enregistrer les créneaux de travail
- **Notifications** : Pour les rappels et alertes

### Architecture du code

```
Planning Manager/
├── Models.swift              # Modèles de données (TimeSlot, WorkPreset, AppState)
├── StorageService.swift      # Gestion du stockage local avec UserDefaults
├── CalendarService.swift     # Intégration avec EventKit pour le calendrier
├── NotificationService.swift # Gestion des notifications locales
├── ContentView.swift         # Interface principale
├── NewTimeSlotView.swift     # Workflow de création de créneaux
├── PresetsView.swift         # Gestion des presets horaires
├── SettingsView.swift        # Configuration et paramètres
├── TimeSlotRowView.swift     # Composant d'affichage des créneaux
└── Planning_ManagerApp.swift # Point d'entrée et configuration App
```

## 🚀 Installation

1. **Cloner le projet**
   ```bash
   git clone [URL_DU_REPO]
   cd Planning\ Manager
   ```

2. **Ouvrir dans Xcode**
   ```bash
   open Planning\ Manager.xcodeproj
   ```

3. **Configuration du Bundle Identifier**
   - Sélectionnez le projet dans Xcode
   - Modifiez le Bundle Identifier selon vos besoins
   - Configurez votre équipe de développement

4. **Compilation et installation**
   - Sélectionnez votre appareil ou simulateur
   - Appuyez sur ⌘+R pour compiler et lancer

## 📋 Utilisation

### Premier lancement
1. **Autorisations** : L'app demande l'accès au calendrier et aux notifications
2. **Configuration** : Les presets par défaut sont automatiquement créés
3. **Rappel hebdomadaire** : Notification programmée pour chaque lundi 8h00

### Workflow typique
1. **Ouvrir l'application** chaque début de semaine
2. **Créer des créneaux** avec le bouton "Nouveau créneau"
   - Choisir la semaine (S, S+1, S+2, S+3)
   - Sélectionner le jour
   - Définir les horaires
   - Ajouter des pauses si nécessaire
3. **Vérifier** la liste des créneaux en attente
4. **Enregistrer** dans le calendrier avec le bouton "Enregistrer planning"

### Utilisation des presets
- **Presets inclus** : "Matin Lidl" (06:00-13:00), "Après-midi Lidl" (13:00-20:00)
- **Créer des presets** : Bouton "Presets" → "Ajouter"
- **Application rapide** : Sélection d'un preset lors de la création d'un créneau

## ⚙️ Services et fonctionnalités avancées

### StorageService
- Stockage local avec UserDefaults
- Sérialisation JSON des données
- Gestion des conflits et statistiques
- Méthodes de nettoyage et maintenance

### CalendarService
- Intégration EventKit
- Création du calendrier "Planning Lidl"
- Gestion des autorisations
- Ajout/suppression d'événements
- Détection de conflits avec autres événements

### NotificationService
- Notifications locales programmées
- Actions personnalisées (Snooze, OK)
- Rappels hebdomadaires
- Alertes de début/fin de créneau
- Gestion des permissions

## 🛠️ Gestion des erreurs

### Autorisations refusées
- **Calendrier** : Redirection vers les Réglages iOS
- **Notifications** : Fonctionnement dégradé sans rappels

### Conflits d'horaires
- Détection automatique lors de l'ajout
- Indicateurs visuels dans l'interface
- Possibilité de forcer l'enregistrement

### Récupération de données
- Sauvegarde automatique après chaque modification
- Restauration des presets par défaut si nécessaire
- Validation des données au chargement

## 📊 Données stockées

### Localement (UserDefaults)
- Liste des créneaux en attente
- Date de dernière mise à jour
- Presets personnalisés
- État des autorisations

### Calendrier iOS
- Événements dans le calendrier "Planning Lidl"
- Alarmes 30 minutes avant chaque créneau
- Métadonnées dans les notes d'événement

## 🔒 Sécurité et confidentialité

- **Données locales** : Stockage uniquement sur l'appareil
- **Pas de serveur externe** : Aucune transmission de données
- **Autorisations granulaires** : Demande uniquement les permissions nécessaires
- **Calendrier privé** : Création d'un calendrier dédié séparé

## 🐛 Dépannage

### L'app ne demande pas les autorisations
- Vérifiez dans Réglages > Planning Manager
- Réinitialisez les autorisations dans Réglages > Général > Transférer ou réinitialiser

### Les notifications ne fonctionnent pas
- Vérifiez les autorisations dans Réglages > Notifications
- Assurez-vous que "Ne pas déranger" n'est pas activé

### Les événements n'apparaissent pas dans le calendrier
- Vérifiez que le calendrier "Planning Lidl" est visible
- Synchronisez les calendriers dans Réglages > Comptes et mots de passe

## 📝 Évolutions futures

- [ ] Export PDF du planning
- [ ] Synchronisation iCloud
- [ ] Widget iOS pour aperçu rapide
- [ ] Apple Watch companion app
- [ ] Intégration Shortcuts Siri
- [ ] Mode sombre avancé
- [ ] Localisation multilingue

## 👨‍💻 Développement

### Structure des données
```swift
// Créneau de travail
struct TimeSlot {
    let weekOffset: WeekOffset    // S, S+1, S+2, S+3
    let weekday: Weekday         // Lundi à Dimanche
    let startTime: Date          // Heure de début
    let endTime: Date           // Heure de fin
    let breakMinutes: Int       // Minutes de pause
}

// Preset horaire
struct WorkPreset {
    let name: String            // "Matin Lidl"
    let startTime: Date        // 06:00
    let endTime: Date         // 13:00
    let defaultBreakMinutes: Int // 30
}
```

### Ajout de nouvelles fonctionnalités
1. Modifier les modèles dans `Models.swift`
2. Mettre à jour `StorageService.swift` pour la persistance
3. Créer/modifier les vues SwiftUI
4. Tester les migrations de données

---

**Planning Manager** - Développé spécialement pour la gestion du planning Lidl
Version 1.0 - Compatible iOS 15.0+