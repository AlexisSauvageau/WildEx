# Schéma de la base

La source de vérité est la migration Flyway [`V1__init.sql`](../../services/backend/src/main/resources/db/migration/V1__init.sql).
Ce schéma n'est qu'une vue d'ensemble : si les deux divergent, c'est la migration qui a raison.

```mermaid
erDiagram
    app_user ||--o{ observation : "prend"
    species  ||--o{ observation : "est vue dans"

    app_user {
        bigint id PK
        varchar username UK
        varchar email UK
        varchar password_hash
        varchar full_name
        varchar bio
        varchar avatar_url
    }
    species {
        bigint id PK
        bigint inat_taxon_id UK
        varchar common_name
        varchar latin_name
        varchar taxon_group
    }
    observation {
        bigint id PK
        bigint user_id FK
        bigint species_id FK
        varchar photo_url
        float latitude
        float longitude
        varchar rarity
        real confidence
        timestamptz observed_at
    }
```

## Rareté

Calculée **à la capture**, puis stockée dans `observation.rarity` : une carte ne change pas de rareté après coup.
Elle dépend de l'espèce **et** du lieu : un cheval à la campagne = `COMMON`, le même en plein centre de Lyon = `LEGENDARY`.
Piste : fréquence d'observation de l'espèce dans un rayon autour du point (données iNaturalist + nos propres observations).
