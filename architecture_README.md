# Architecture du projet Flutter — Guide des répertoires

Ce document explique en détail le rôle de chaque répertoire dans l'architecture proposée afin que n'importe quel intervenant puisse rapidement prendre la main sur le projet.

> **But :** fournir une vision claire des responsabilités, des conventions et des exemples de fichiers pour faciliter l'onboarding, le développement et la maintenance.

---

## Sommaire
1. Introduction et principes
2. Vue d'ensemble de l'arborescence
3. Détail par répertoire
   - `lib/core/`
   - `lib/data/`
   - `lib/domain/`
   - `lib/presentation/`
4. Conventions de code et bonnes pratiques
5. Onboarding rapide pour un nouveau contributeur
6. Tests, CI/CD et release
7. Checklist de revue de PR
8. Annexes : exemples de fichiers

---

## 1. Introduction et principes

L'architecture suit le pattern **clean architecture** adapté pour Flutter (séparation claire entre présentation, domaine et données). Objectifs :

- **Séparation des responsabilités** : chaque couche a une responsabilité unique.
- **Testabilité** : logique métier isolée pour tests unitaires.
- **Maintenabilité** : répertoires et conventions clairs pour faciliter la lecture et l'extension.
- **Réutilisabilité** : composants UI et widgets réutilisables.

Nom du dossier racine du code : `lib/`.

---

## 2. Vue d'ensemble de l'arborescence

```
lib/
├── core/
│   ├── constants/          # app_constants.dart, routes.dart
│   ├── services/           # api_service.dart, storage_service.dart
│   ├── utils/              # extensions/, validators/
│   └── theme/              # app_theme.dart, colors.dart, text_styles.dart
├── data/
│   ├── datasources/        # remote/, local/
│   ├── models/             # api models
│   └── repositories/       # implementations/
├── domain/
│   ├── entities/           # business objects
│   └── usecases/           # login_usecase.dart, get_tasks_usecase.dart
└── presentation/
    ├── providers/          # Riverpod providers
    ├── views/              # screens/
    ├── widgets/            # reusable components
    └── controllers/        # business logic controllers
```

---

## 3. Détail par répertoire

### `lib/core/`
**Rôle général :** Contient les éléments transverses partagés par tout le projet (configuration, services globaux, utilitaires, thèmes).

**Sous-répertoires & fichiers clés :**

- `constants/` :
  - Contient les constantes globales (noms, clés, timeout réseau, endpoints simples partagés, clés de stockage local). Exemples : `app_constants.dart`, `env.dart`, `routes.dart`.
  - *Bonnes pratiques* : garder uniquement des constantes immuables et documentées.

- `services/` :
  - Services accessibles globalement (singletons) — ex : `api_service.dart` (client HTTP configuré), `storage_service.dart` (accès au SharedPreferences / secure_storage), `navigation_service.dart` si on utilise navigation par service.
  - *Responsabilité* : encapsuler les bibliothèques externes et fournir une interface stable aux autres couches.

- `utils/` :
  - Fonctions utilitaires et helpers non business : extensions (StringExtension, DateTimeExtension), validateurs de formulaire, parseurs, helpers de logging.
  - Eviter d'y coller de la logique métier.

- `theme/` :
  - Design system applicatif : `app_theme.dart`, `colors.dart`, `text_styles.dart`, `spacing.dart`.
  - Centre les décisions UI globales (font, palette, tokens). Utiliser ce dossier pour garantir une apparence cohérente.

**Exemples d'utilisation :**
- `presentation` importe `core/theme/app_theme.dart` pour styliser les écrans.
- `data` utilise `core/services/api_service.dart` pour exécuter les requêtes HTTP.


---

### `lib/data/`
**Rôle général :** Implémentation concrète des mécanismes de persistance et d'accès aux sources externes (API REST, base locale, fichiers). Cette couche connaît les détails d'implémentation.

**Sous-répertoires & fichiers clés :**

- `datasources/` :
  - `remote/` : clients et adaptateurs pour API distante (ex. `task_remote_datasource.dart`) — responsable de la transformation de la réponse HTTP en *models*.
  - `local/` : clients pour la base locale (sqflite, sembast), cache, ou stockage secure (`task_local_datasource.dart`).
  - *Règle* : ces classes doivent rester simples : appeler l'API/local et convertir en `Model`.

- `models/` :
  - Contient les classes de mapping (DTO) utilisées pour sérialiser/désérialiser JSON et communiquer entre `data` et `domain`.
  - Exemple : `task_model.dart` avec `fromJson()` / `toJson()` et conversion `toEntity()`.

- `repositories/` :
  - Implémentations concrètes des interfaces de `domain/repositories`. Elles orchestrent `datasources` et appliquent la logique d'assemblage des données (ex : combinaison cache + api, stratégie de fallback).
  - Exemple : `task_repository_impl.dart` implémente `TaskRepository` et expose des méthodes comme `Future<Either<Failure, List<Task>>> getTasks()`.

**Points importants :**
- Ne pas exposer `Model` directement à la `presentation` ; la conversion vers `Entity` du domaine doit être effectuée ici ou via de petites méthodes de mapping.
- Gérer proprement les erreurs et transformer en objets d'erreur ou en type `Either` / `Result` selon la convention du projet.

---

### `lib/domain/`
**Rôle général :** Couche métier — contient les règles métier, entités et interfaces abstraites (contrats). Aucune dépendance sur Flutter ou sur des packages externes à la logique métier.

**Sous-répertoires & fichiers clés :**

- `entities/` :
  - Objets métier purs (POJO): ex. `Task`, `User`, `Session`. Ils contiennent seulement des propriétés et éventuellement des méthodes de validation légère.
  - Ces objets doivent être importables sans dépendance Flutter (pure Dart), pour faciliter les tests unitaires.

- `usecases/` :
  - Cas d'utilisation (ou interactor) qui expriment les opérations que l'application peut réaliser — ex : `LoginUsecase`, `GetTasksUsecase`, `CreateTaskUsecase`.
  - Les usecases reçoivent les interfaces de repository (abstractions) et orchestrent l'exécution (validation, enchaînement des appels, règles métiers). Ils retournent des résultats simples (ex: `Future<Either<Failure, User>>`).

- `repositories/`  :
  - Déclarations d'interfaces (contrats) que la couche `data` implémente.

**Principes :**
- La couche `domain` ne doit importer aucun fichier de `data` ni de `presentation`.
- Le code ici est le plus stable et change rarement.

---

### `lib/presentation/`
**Rôle général :** Tout ce qui est lié à l'UI et à l'interaction utilisateur : écrans, widgets, providers/state management et contrôleurs qui orchestrent la logique d'interface.

**Sous-répertoires & fichiers clés :**

- `providers/` :
  - Définitions des providers Riverpod / Provider / Bloc selon le choix technique. Contient la configuration des providers (scopes, providers globaux).
  - Exemples : `auth_provider.dart`, `task_list_provider.dart`.

- `views/` :
  - Écrans de l'application (pages). Chaque écran doit être contenu dans son propre dossier contenant :
    - `screen.dart` (widget principal)
    - `screen_state.dart` (si séparation nécessaire)
    - `screen_view.dart` (version plus pure de la vue)
  - Exemple d'arborescence : `views/tasks/task_list_screen.dart`, `views/tasks/task_detail_screen.dart`.

- `widgets/` :
  - Composants UI réutilisables à travers l'application (boutons personnalisés, input fields, cards, modals). Exemples : `primary_button.dart`, `task_card.dart`.
  - *Règle* : les widgets doivent rester indépendants (stateless idéalement) et recevoir des données via paramètres.

- `controllers/` :
  - Classes qui contiennent la logique de l'interface et les interactions (parfois appelées *viewmodels*). Elles consomment les `usecases` du domaine et exposent un état pour la vue.
  - Exemple : `TaskController` qui appelle `GetTasksUsecase` et transforme la donnée en état observable.

**Flux de données typique :**
1. `View` dispatch une action (ex : `refresh`) vers un `Provider`/`Controller`.
2. `Controller` appelle un `Usecase` du `domain`.
3. `Usecase` utilise un `Repository` (contrat) pour obtenir les données.
4. `Repository` est implémenté par `data/repositories` qui communique avec `datasources`.
5. Les données retournent au `Controller` puis la `View` est mise à jour.

---

## 4. Conventions de code et bonnes pratiques

- **Structure des imports** :
  - Regrouper : Flutter / packages externes / imports relatifs.
  - Utiliser `export` files quand un module a beaucoup de fichiers (ex : `presentation/widgets/widgets.dart`).

- **Nommage** :
  - Fichiers : `snake_case.dart` (ex : `task_repository_impl.dart`).
  - Classes : `PascalCase` (ex : `TaskRepositoryImpl`).
  - Méthodes / variables : `camelCase`.

- **Dépendances** :
  - Injecter via constructeur (DI) — utiliser `get_it` ou `riverpod` pour la résolution dans l'app, mais préférer l'injection manuelle dans les tests.

- **Gestion des erreurs** :
  - Utiliser un système uniforme (ex : `Either<Failure, T>` ou `Result<T>`).
  - Ne pas faire de `print` pour la gestion d'erreur en production — utiliser un logger (ex : `logger` package) centralisé dans `core/services`.

- **Tests** :
  - Tests unitaires pour `domain` (usecases, entities).
  - Tests d'intégration pour `data` (datasources + repositories) — mocker les réponses réseaux.
  - Tests widget pour `presentation` (écrans critiques).

---

## 5. Onboarding rapide pour un nouveau contributeur

1. Cloner le dépôt et ouvrir le projet.
2. Lire ce document 
3. Installer les dépendances : `flutter pub get`.
4. Lancer l'application en mode debug : `flutter run`.
5. Localiser le feature sur laquelle travailler :
   - Trouver le `view` dans `lib/presentation/views/`.
   - Remonter vers le `controller` / `provider` correspondant.
   - Suivre jusqu'au `usecase` dans `domain` puis au `repository` et `datasources` dans `data`.
6. Executer les tests : `flutter test`.

---

## 6. Tests, CI/CD et release

- **Tests** : organiser les tests sous `test/` en miroir de `lib/` (ex : `test/domain/usecases/get_tasks_usecase_test.dart`).
- **CI** : configurer une pipeline (GitHub Actions / GitLab CI) qui exécute :
  - `flutter analyze`
  - `flutter test --coverage`
  - `flutter format --set-exit-if-changed .`
- **Release** :
  - Automatiser la génération de builds (fastlane recommandé) et la mise à jour des versions dans `pubspec.yaml`.

---

## 7. Checklist de revue de PR

- Le code est-il testé (unit / widget) ?
- Respect des conventions de nommage et style (`flutter format`).
- Les imports sont-ils optimisés ?
- Les messages de commit / PR sont-ils clairs et décrivent l'intention ?
- Aucun secret n'est présent dans le code (pas de clés dans `constants`).
- Performance : pas de widgets lourds dans la tree principale sans optimisation.

---

## 8. Annexes : exemples de fichiers

### Exemple minimal `app_constants.dart`
```dart
class AppConstants {
  static const String baseUrl = 'https://api.example.com';
  static const int requestTimeout = 15; // secondes
}
```

### Exemple minimal `task_model.dart`
```dart
class TaskModel {
  final String id;
  final String title;

  TaskModel({required this.id, required this.title});

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'] as String,
    title: json['title'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'title': title};

  Task toEntity() => Task(id: id, title: title);
}
```

### Exemple minimal `get_tasks_usecase.dart`
```dart
class GetTasksUsecase {
  final TaskRepository repository;
  GetTasksUsecase(this.repository);

  Future<Either<Failure, List<Task>>> call() async {
    return await repository.getTasks();
  }
}
```

### Exemple minimal `task_list_provider.dart` (Riverpod)
```dart
final taskListProvider = StateNotifierProvider<TaskListController, TaskListState>((ref) {
  final getTasks = ref.read(getTasksUsecaseProvider);
  return TaskListController(getTasks);
});
```

---

_Pour toute question ou précision, ajouter un ticket dans le tracker ou ouvrir une PR avec la proposition de changement._

