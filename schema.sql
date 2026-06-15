-- DNS Sentinel schema (PostgreSQL 16)

CREATE TABLE clients (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT,
    ip_address  INET NOT NULL UNIQUE,
    mac_address MACADDR,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE dns_queries (
    id            BIGSERIAL PRIMARY KEY,
    client_id     BIGINT NOT NULL REFERENCES clients (id) ON DELETE CASCADE,
    query_name    TEXT NOT NULL,
    query_type    TEXT NOT NULL,
    response_code INTEGER,
    resolved_ips  INET[],
    queried_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_dns_queries_client_id ON dns_queries (client_id);
CREATE INDEX idx_dns_queries_queried_at ON dns_queries (queried_at);
CREATE INDEX idx_dns_queries_query_name ON dns_queries (query_name);

CREATE TABLE conversations (
    id         BIGSERIAL PRIMARY KEY,
    client_id  BIGINT REFERENCES clients (id) ON DELETE SET NULL,
    title      TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_conversations_client_id ON conversations (client_id);

CREATE TABLE anomaly_flags (
    id              BIGSERIAL PRIMARY KEY,
    client_id       BIGINT NOT NULL REFERENCES clients (id) ON DELETE CASCADE,
    dns_query_id    BIGINT REFERENCES dns_queries (id) ON DELETE SET NULL,
    conversation_id BIGINT REFERENCES conversations (id) ON DELETE SET NULL,
    anomaly_type    TEXT NOT NULL,
    severity        TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    description     TEXT,
    status          TEXT NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'investigating', 'resolved', 'dismissed')),
    detected_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at     TIMESTAMPTZ
);

CREATE INDEX idx_anomaly_flags_client_id ON anomaly_flags (client_id);
CREATE INDEX idx_anomaly_flags_status ON anomaly_flags (status);
CREATE INDEX idx_anomaly_flags_detected_at ON anomaly_flags (detected_at);
