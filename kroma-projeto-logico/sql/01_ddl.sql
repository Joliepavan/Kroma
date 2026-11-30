-- Kroma: esquema relacional PostgreSQL (10 tabelas).
-- Execute em uma base de dados dedicada: os DROP abaixo removem o esquema anterior.

DROP TABLE IF EXISTS e_conduzido CASCADE;
DROP TABLE IF EXISTS fabrica CASCADE;
DROP TABLE IF EXISTS condicao_otima CASCADE;
DROP TABLE IF EXISTS cepa_lote CASCADE;
DROP TABLE IF EXISTS leitura CASCADE;
DROP TABLE IF EXISTS sensor CASCADE;
DROP TABLE IF EXISTS operador CASCADE;
DROP TABLE IF EXISTS lote CASCADE;
DROP TABLE IF EXISTS biorreator CASCADE;
DROP TABLE IF EXISTS parametro CASCADE;

CREATE TABLE parametro (
    parametro_usado VARCHAR(80) PRIMARY KEY,
    unidade_grandeza VARCHAR(40) NOT NULL
);

CREATE TABLE biorreator (
    id_biorreator INTEGER PRIMARY KEY,
    modelo VARCHAR(100) NOT NULL,
    capacidade INTEGER NOT NULL CHECK (capacidade > 0),
    material VARCHAR(100) NOT NULL
);

CREATE TABLE sensor (
    id_sensor INTEGER PRIMARY KEY,
    id_biorreator INTEGER NOT NULL REFERENCES biorreator (id_biorreator),
    parametro_usado VARCHAR(80) NOT NULL REFERENCES parametro (parametro_usado),
    modelo VARCHAR(100) NOT NULL,
    resolucao INTEGER NOT NULL CHECK (resolucao > 0),
    data_ultima_calibracao TIMESTAMP NOT NULL,
    UNIQUE (id_sensor, parametro_usado)
);

CREATE TABLE leitura (
    id_leitura BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_sensor INTEGER NOT NULL,
    parametro_usado VARCHAR(80) NOT NULL,
    data_hora TIMESTAMP NOT NULL,
    valor_medido DECIMAL(12, 4) NOT NULL,
    FOREIGN KEY (id_sensor) REFERENCES sensor (id_sensor),
    FOREIGN KEY (parametro_usado) REFERENCES parametro (parametro_usado),
    FOREIGN KEY (id_sensor, parametro_usado)
        REFERENCES sensor (id_sensor, parametro_usado)
);

CREATE INDEX idx_leitura_sensor_data_hora
    ON leitura (id_sensor, data_hora);

CREATE TABLE lote (
    id_lote INTEGER PRIMARY KEY
);

CREATE TABLE cepa_lote (
    id_lote INTEGER NOT NULL REFERENCES lote (id_lote),
    cepa VARCHAR(150) NOT NULL,
    PRIMARY KEY (id_lote, cepa)
);

CREATE TABLE operador (
    id_operador INTEGER PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    formacao VARCHAR(150) NOT NULL
);

CREATE TABLE fabrica (
    id_biorreator INTEGER NOT NULL REFERENCES biorreator (id_biorreator),
    id_lote INTEGER NOT NULL REFERENCES lote (id_lote),
    data_hora_inicio TIMESTAMP NOT NULL,
    data_hora_fim TIMESTAMP,
    PRIMARY KEY (id_biorreator, id_lote, data_hora_inicio),
    CHECK (data_hora_fim IS NULL OR data_hora_fim > data_hora_inicio)
);

CREATE TABLE e_conduzido (
    id_operador INTEGER NOT NULL REFERENCES operador (id_operador),
    id_lote INTEGER NOT NULL REFERENCES lote (id_lote),
    PRIMARY KEY (id_operador, id_lote)
);

CREATE TABLE condicao_otima (
    id_lote INTEGER NOT NULL REFERENCES lote (id_lote),
    parametro_usado VARCHAR(80) NOT NULL REFERENCES parametro (parametro_usado),
    min_faixa DECIMAL(12, 4) NOT NULL,
    max_faixa DECIMAL(12, 4) NOT NULL,
    PRIMARY KEY (id_lote, parametro_usado),
    CHECK (max_faixa >= min_faixa)
);
