PRAGMA foreign_keys = ON;

CREATE TABLE assets (
    asset_id     INTEGER PRIMARY KEY,
    asset_code   TEXT NOT NULL UNIQUE,
    name         TEXT NOT NULL,
    level        TEXT NOT NULL CHECK (level IN ('system','subsystem','component')),
    parent_id    INTEGER REFERENCES assets(asset_id),
    install_date TEXT
);

CREATE TABLE engineering_assets (
    eng_code TEXT PRIMARY KEY,
    name     TEXT NOT NULL,
    level    TEXT NOT NULL
);

CREATE TABLE failure_codes (
    failure_code_id    TEXT PRIMARY KEY,
    failure_mode       TEXT NOT NULL,
    failure_mechanism  TEXT NOT NULL,
    maintenance_action TEXT NOT NULL,
    severity_class     TEXT CHECK (severity_class IN ('I','II','III','IV')),
    occurrence_level   TEXT CHECK (occurrence_level IN ('A','B','C','D','E')),
    degradation_trend  TEXT
);

CREATE TABLE health_indicators (
    indicator_id    TEXT PRIMARY KEY,
    name            TEXT NOT NULL,
    unit            TEXT,
    indicator_type  TEXT CHECK (indicator_type IN ('measured','derived')),
    failure_code_id TEXT REFERENCES failure_codes(failure_code_id)
);

CREATE TABLE sensor_readings (
    reading_id   INTEGER PRIMARY KEY,
    ts           TEXT NOT NULL,
    asset_id     INTEGER NOT NULL REFERENCES assets(asset_id),
    indicator_id TEXT NOT NULL REFERENCES health_indicators(indicator_id),
    value        REAL
);
CREATE INDEX idx_readings ON sensor_readings (asset_id, indicator_id, ts);

CREATE TABLE spare_parts (
    part_id   INTEGER PRIMARY KEY,
    part_code TEXT NOT NULL UNIQUE,
    name      TEXT NOT NULL,
    asset_id  INTEGER REFERENCES assets(asset_id),
    stock_qty INTEGER,
    unit_cost REAL
);

CREATE TABLE work_orders (
    wo_id           INTEGER PRIMARY KEY,
    asset_id        INTEGER NOT NULL REFERENCES assets(asset_id),
    failure_code_id TEXT REFERENCES failure_codes(failure_code_id),
    wo_type         TEXT NOT NULL CHECK (wo_type IN ('PM','CM')),
    origin          TEXT CHECK (origin IN ('schedule','anomaly','failure')),
    status          TEXT NOT NULL CHECK (status IN ('created','planned','in_progress','closed')),
    created_at      TEXT NOT NULL,
    planned_at      TEXT,
    closed_at       TEXT,
    duration_h      REAL,
    cost            REAL,
    scenario        TEXT CHECK (scenario IN ('S0','S1','S2'))
);

CREATE TABLE anomalies (
    anomaly_id    INTEGER PRIMARY KEY,
    asset_id      INTEGER NOT NULL REFERENCES assets(asset_id),
    indicator_id  TEXT NOT NULL REFERENCES health_indicators(indicator_id),
    detected_at   TEXT NOT NULL,
    value         REAL,
    threshold     REAL,
    work_order_id INTEGER REFERENCES work_orders(wo_id)
);


