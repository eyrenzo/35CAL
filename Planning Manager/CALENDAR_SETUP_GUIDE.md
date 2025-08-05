# 📅 GUIDE CONFIGURATION CALENDRIER - Planning Manager

## 🎯 Étapes OBLIGATOIRES pour l'accès au calendrier iOS

### 1️⃣ CONFIGURATION XCODE - Permissions Calendrier

**📁 Dans Xcode :**
1. Sélectionnez le **projet Planning Manager** (icône bleue en haut)
2. Cliquez sur **"Planning Manager"** dans TARGETS
3. Allez à l'onglet **"Info"**
4. Dans **"Custom iOS Target Properties"**, cliquez **"+"** 
5. Ajoutez ces 4 permissions :

```
Key: NSCalendarsUsageDescription
Type: String
Value: Planning Manager a besoin d'accéder à vos calendriers pour créer et gérer vos créneaux de travail.

Key: NSCalendarsFullAccessUsageDescription  
Type: String
Value: Planning Manager a besoin d'un accès complet à vos calendriers pour créer, modifier et supprimer vos créneaux de travail.

Key: NSCalendarsWriteOnlyAccessUsageDescription
Type: String  
Value: Planning Manager a besoin d'écrire dans vos calendriers pour créer vos créneaux de travail.

Key: NSRemindersUsageDescription
Type: String
Value: Planning Manager peut accéder à vos rappels pour synchroniser votre planning.
```

### 2️⃣ CAPABILITIES - EventKit

**📁 Dans le même écran Xcode :**
1. Allez à l'onglet **"Signing & Capabilities"**
2. Cliquez **"+ Capability"**
3. Recherchez et ajoutez **"App Groups"** (optionnel)

### 3️⃣ COMPILE ET TEST

**🔄 Actions :**
1. **Clean Build Folder** : `Product > Clean Build Folder`
2. **Recompiler** : `Cmd + B`
3. **Installer sur iPhone** : `Cmd + R`

### 4️⃣ PREMIERS TESTS

**📱 Sur l'iPhone :**
1. **Lancez l'app** → iOS devrait demander l'autorisation automatiquement
2. **Acceptez "Autoriser"** dans la popup
3. Si pas de popup → Allez dans **Réglages > Confidentialité > Calendriers**
4. **Activez "Planning Manager"**

### 5️⃣ VERIFICATION

**✅ Tests de vérification :**
- L'icône ⚙️ Paramètres doit apparaître en haut à droite
- Dans Paramètres > Calendrier : liste des calendriers disponibles
- Créez un créneau test → doit apparaître dans l'app Calendrier iOS

## 🚨 PROBLEMES FREQUENTS

**❌ "Pas de popup de permissions"**
→ Supprimez l'app, recompilez depuis Xcode, réinstallez

**❌ "Calendriers vides dans Paramètres"**  
→ Permissions pas configurées dans Xcode

**❌ "App crash à la création"**
→ Vérifiez les 4 permissions dans Info.plist

## ✅ VERIFICATION FINALE

**🎯 L'app doit :**
1. ✅ Demander automatiquement les permissions au 1er lancement
2. ✅ Afficher la liste des calendriers dans Paramètres
3. ✅ Créer des événements dans le calendrier iOS choisi
4. ✅ Pas d'erreur "accès refusé"

---
**📞 Support :** Si problème persiste, envoyez une capture d'écran des permissions dans Xcode.