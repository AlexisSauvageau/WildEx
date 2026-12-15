# WildEx

Appli mobile de collection de cartes animales, façon Pokémon GO : on photographie un animal, une IA identifie l'espèce, et on débloque sa carte.
La **rareté** dépend de l'espèce **et** du lieu : un cheval à la campagne est commun, le même en plein centre-ville est légendaire.
Toutes les captures apparaissent sur une carte.

**Stack** : Flutter · Spring Boot · PostgreSQL · OpenStreetMap · iNaturalist (reconnaissance d'espèces, à valider)

**Équipe** : Ali (design / UI) · Alexis (front) · Axel (back)

## Structure

```
WildEx/
├── apps/mobile/          # Appli Flutter
├── services/backend/     # API Spring Boot (Gradle Kotlin DSL, Java 21)
├── docs/api/             # Contrat API (openapi.yaml) et schéma de la base
└── .github/workflows/    # CI : une pipeline par dossier, déclenchée seulement s'il a changé
```

## Lancer en local

### Tout en une commande (Windows)

```powershell
.\dev.ps1            # back + appli dans Chrome, fenêtre format téléphone
.\dev.ps1 -Android   # back + appli dans l'émulateur Android (wildex_pixel)
```

Le script démarre Docker si besoin, Postgres, le back, attend qu'il réponde, puis lance Flutter
(`r` = hot reload, `q` = quitter). Quitter Flutter arrête aussi le back. Logs du back : `services/backend/backend.log`.

### Backend

Prérequis : Java 21 et Docker Desktop **démarré**.

```bash
cd services/backend
./gradlew bootRun      # Windows : .\gradlew.bat bootRun
```

Postgres est démarré automatiquement depuis `compose.yaml` (base `wildex`, user/mdp `wildex`, port **5433**).
API sur http://localhost:8080 (santé : http://localhost:8080/actuator/health).

Tests : `./gradlew build` (lance un Postgres jetable via Testcontainers, Docker requis).

### Mobile

Prérequis : Flutter (stable).

```bash
cd apps/mobile
flutter pub get
flutter run
```

Depuis un émulateur Android, le back est joignable sur `http://10.0.2.2:8080` (et non `localhost`).

## Règles de travail

- `main` doit toujours compiler : on travaille sur une branche (`feat/auth`, `fix/map-zoom`…) et on merge par Pull Request.
- La CI doit être verte avant de merger.
- Un changement d'API = mettre à jour [`docs/api/openapi.yaml`](docs/api/openapi.yaml) dans la même PR.
- Un changement de base = une **nouvelle** migration Flyway (`V2__...sql`) : ne jamais modifier une migration déjà mergée.
