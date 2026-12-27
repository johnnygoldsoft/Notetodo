# 📝 Note ToDo

Application Flutter de gestion de notes et de tâches avec rappels programmés,
stockage local SQLite et interface Material 3 (thème clair/sombre système).

---

## ✨ Fonctionnalités

### Notes
- Créer, modifier et supprimer une note (avec confirmation).
- Note avec titre seul ou contenu seul : si le titre est vide, le premier mot
  du contenu devient le titre.
- Recherche instantanée dans le titre et le contenu.
- Date de création conservée lors d'une modification.
- Grille responsive avec couleurs stables par note.

### Tâches
- Ajouter, modifier, supprimer et marquer une tâche comme terminée.
- Rappels programmés avec notifications locales.
- Validation des rappels (date future obligatoire).
- Annulation automatique de la notification lorsque la tâche est supprimée,
  terminée ou que le rappel est retiré.
- Gestion des permissions Android 13+ (`POST_NOTIFICATIONS`) et des alarmes
  exactes Android 12+.
- Message explicite si une permission est refusée ou si la planification échoue.

### Interface
- Thème Material 3 clair/sombre suivant le réglage système.
- Mise en page adaptée aux téléphones, tablettes et grands écrans.
- Prise en charge de l'agrandissement du texte.
- États vides distincts, retours utilisateur par SnackBar.

---

## 🏗️ Architecture

Architecture **feature-first** inspirée de la Clean Architecture, avec
**Riverpod** pour l'état et l'injection de dépendances.

```text
lib/
├── main.dart                      # bootstrap (SQLite desktop, notifications)
├── app.dart                       # MaterialApp + thèmes
├── core/
│   ├── database/                  # AppDatabase (schéma v2 + migration v1→v2)
│   ├── notifications/             # ReminderScheduler + implémentation locale
│   ├── theme/                     # thème clair/sombre, palette des cartes
│   ├── utils/                     # formatage de dates
│   └── widgets/                   # SnackBar, dialogue de confirmation
└── features/
    ├── notes/
    │   ├── domain/                # Note, NoteRepository, use cases
    │   ├── data/                  # NoteModel, source SQLite, repository impl
    │   └── presentation/          # providers Riverpod, écrans, widgets
    ├── todos/
    │   ├── domain/                # Todo, TodoRepository, use cases
    │   ├── data/                  # TodoModel, source SQLite, repository impl
    │   └── presentation/          # providers Riverpod, écrans, widgets
    ├── shell/                     # HomeShell (Scaffold unique + IndexedStack)
    └── credits/                   # écran de crédits
```

Règle de dépendance : `presentation → domain ← data`, avec `core` partagé.
Le domaine ne dépend d'aucun plugin Flutter (SQLite, notifications).

### Gestion de l'état (Riverpod)
- `AsyncNotifierProvider` pour les listes de notes et de tâches
  (`AsyncValue` gère chargement / erreur / données).
- Providers dérivés pour la recherche des notes.
- `StateProvider` pour l'onglet actif.
- Rechargement automatique après chaque mutation, rafraîchissement par
  glissement (`RefreshIndicator`).

---

## 🛠️ Technologies

- Flutter / Dart (Dart >= 3.4.3)
- `flutter_riverpod` : état et injection de dépendances
- `sqflite` + `sqflite_common_ffi` : base locale (mobile + desktop/tests)
- `flutter_local_notifications`, `timezone`, `flutter_timezone` : rappels
- `intl` : formatage des dates
- `url_launcher` : lien GitHub de l'écran crédits

---

## 🚀 Installation et lancement

Prérequis : Flutter stable installé (JDK 17+ et Android SDK 37 pour les builds
Android), un appareil/émulateur Android ou iOS.

```bash
git clone https://github.com/johnnygoldsoft/Notetodo.git
cd Notetodo
flutter pub get
flutter run
```

### Qualité et tests

```bash
flutter analyze
flutter test
```

Les tests couvrent :
- les règles métier des notes et des tâches (use cases, fakes) ;
- les repositories SQLite (via `sqflite_common_ffi`, base en mémoire) ;
- la migration de base v1 → v2 ;
- les providers Riverpod ;
- un parcours widget (création de note puis changement d'onglet).

---

## 📱 Rappels et permissions

- **Android 13+** : la permission `POST_NOTIFICATIONS` est demandée au premier
  rappel programmé.
- **Android 12+** : l'accès aux alarmes exactes (`SCHEDULE_EXACT_ALARM`) est
  vérifié et demandé si nécessaire.
- **iOS / macOS** : la permission de notification est demandée lors de la
  programmation du premier rappel.
- Les notifications ne sont pas prises en charge sur le web ; l'application
  affiche alors un message clair.

---

## 🔐 Build Android release

Par défaut, faute de clé configurée, le build release utilise la signature de
debug (pratique pour tester localement). Pour publier :

1. Créez un keystore puis copiez `android/key.properties.example` vers
   `android/key.properties` en renseignant vos identifiants.
2. Placez le fichier `.jks` à l'emplacement indiqué par `storeFile`.
3. Lancez :

```bash
flutter build apk --release
# ou
flutter build appbundle --release
```

`android/key.properties` et les keystores sont ignorés par Git.

---

## ⚠️ Limites connues

- Pas de synchronisation cloud (les données restent locales).
- Les notifications programmées ne sont pas disponibles sur le web.
- Pas encore de catégories/étiquettes ni de recherche dans les tâches.

---

## 🗺️ Pistes futures

- Synchronisation cloud et sauvegarde/export.
- Catégories et étiquettes.
- Recherche et filtres sur les tâches.
- Choix manuel du thème clair/sombre dans les réglages.

---

## 🤝 Contribution

1. Forkez le dépôt.
2. Créez une branche : `git checkout -b feature/ma-fonctionnalite`.
3. Vérifiez `flutter analyze` et `flutter test`.
4. Ouvrez une Pull Request.

La CI GitHub Actions exécute `flutter analyze` et `flutter test` sur les
pull requests et les push sur `main`.

---

## 📄 Licence

Ce projet est sous licence MIT. Voir [LICENSE](LICENSE).

## ❤️ Remerciements

- Communauté Flutter pour la documentation et les exemples.
- Icônes et assets : Flaticon, Undraw.

---

**Développeur :** [JohnnyGolSoft](https://github.com/johnnygoldsoft)  
📨 Contact : johnnygoldsoft@gmail.com
