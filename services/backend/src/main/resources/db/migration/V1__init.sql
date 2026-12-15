-- Schéma initial WildEx. Ne jamais modifier une migration déjà mergée : créer V2__..., V3__...

CREATE TABLE app_user (
    id            BIGSERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    username      VARCHAR(30)  NOT NULL UNIQUE,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    bio           VARCHAR(500),
    avatar_url    VARCHAR(500),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Une espèce = une carte à collectionner. inat_taxon_id = identifiant iNaturalist.
CREATE TABLE species (
    id            BIGSERIAL PRIMARY KEY,
    inat_taxon_id BIGINT       UNIQUE,
    common_name   VARCHAR(100) NOT NULL,
    latin_name    VARCHAR(150) NOT NULL,
    taxon_group   VARCHAR(50)  NOT NULL,
    habitat       VARCHAR(100),
    description   TEXT,
    image_url     VARCHAR(500)
);

-- Une observation = une photo prise par un utilisateur, à un endroit.
-- La rareté est calculée à la capture (espèce + lieu) et figée ici.
CREATE TABLE observation (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT           NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    species_id  BIGINT           NOT NULL REFERENCES species (id),
    photo_url   VARCHAR(500)     NOT NULL,
    latitude    DOUBLE PRECISION NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude   DOUBLE PRECISION NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    rarity      VARCHAR(20)      NOT NULL CHECK (rarity IN ('COMMON', 'UNCOMMON', 'RARE', 'LEGENDARY')),
    confidence  REAL             NOT NULL CHECK (confidence BETWEEN 0 AND 1),
    observed_at TIMESTAMPTZ      NOT NULL DEFAULT now()
);

CREATE INDEX idx_observation_user ON observation (user_id);
CREATE INDEX idx_observation_species ON observation (species_id);
CREATE INDEX idx_observation_location ON observation (latitude, longitude);
