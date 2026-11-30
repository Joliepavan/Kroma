-- Dados demonstrativos determinísticos para consultas e testes do Kroma.
INSERT INTO parametro (parametro_usado, unidade_grandeza) VALUES
    ('pH', 'unidade de pH'),
    ('Temperatura', '°C'),
    ('Oxigênio Dissolvido', '% saturação'),
    ('Vazão', 'L/min');

INSERT INTO biorreator (id_biorreator, modelo, capacidade, material) VALUES
    (1, 'STR piloto BR-01', 50, 'Aço inoxidável 316L'),
    (2, 'Airlift BR-02', 30, 'Vidro borossilicato');

INSERT INTO sensor (id_sensor, id_biorreator, parametro_usado, modelo, resolucao, data_ultima_calibracao) VALUES
    (101, 1, 'pH', 'Mettler Toledo InPro 3100', 1000, TIMESTAMP '2026-01-15 09:00:00'),
    (102, 1, 'Temperatura', 'Pt100 classe A', 100, TIMESTAMP '2026-02-10 10:30:00'),
    (103, 1, 'Oxigênio Dissolvido', 'Hamilton VisiFerm', 1000, TIMESTAMP '2026-03-02 08:00:00'),
    (104, 1, 'Vazão', 'Bronkhorst EL-FLOW', 100, TIMESTAMP '2026-02-20 14:00:00'),
    (201, 2, 'pH', 'Mettler Toledo InPro 3250', 1000, TIMESTAMP '2026-04-04 11:00:00'),
    (202, 2, 'Temperatura', 'Pt100 classe A', 100, TIMESTAMP '2026-04-04 11:15:00');

INSERT INTO lote (id_lote) VALUES (5001), (5002);

INSERT INTO cepa_lote (id_lote, cepa) VALUES
    (5001, 'Saccharomyces cerevisiae K-12'),
    (5001, 'Lactobacillus plantarum LP-90'),
    (5002, 'Escherichia coli Kroma-BL21');

INSERT INTO operador (id_operador, nome, formacao) VALUES
    (301, 'Mariana Costa', 'Engenharia de Bioprocessos'),
    (302, 'Rafael Mendes', 'Biotecnologia'),
    (303, 'Camila Rocha', 'Química Industrial');

INSERT INTO fabrica (id_biorreator, id_lote, data_hora_inicio, data_hora_fim) VALUES
    (1, 5001, TIMESTAMP '2026-11-28 08:00:00', NULL),
    (2, 5002, TIMESTAMP '2026-11-20 07:30:00', TIMESTAMP '2026-11-22 18:00:00');

INSERT INTO e_conduzido (id_operador, id_lote) VALUES
    (301, 5001), (302, 5001), (303, 5002);

INSERT INTO condicao_otima (id_lote, parametro_usado, min_faixa, max_faixa) VALUES
    (5001, 'pH', 6.8000, 7.2000),
    (5001, 'Temperatura', 36.0000, 38.0000),
    (5001, 'Oxigênio Dissolvido', 30.0000, 60.0000),
    (5001, 'Vazão', 1.0000, 3.0000),
    (5002, 'pH', 6.5000, 7.5000),
    (5002, 'Temperatura', 29.0000, 31.0000);

-- 16 leituras; pH 6.55 e 7.35 estão fora da faixa [6.8, 7.2] do lote ativo 5001.
INSERT INTO leitura (id_sensor, parametro_usado, data_hora, valor_medido) VALUES
    (101, 'pH', TIMESTAMP '2026-11-30 08:00:00', 7.0100),
    (102, 'Temperatura', TIMESTAMP '2026-11-30 08:00:00', 37.1000),
    (103, 'Oxigênio Dissolvido', TIMESTAMP '2026-11-30 08:00:00', 45.0000),
    (104, 'Vazão', TIMESTAMP '2026-11-30 08:00:00', 2.1000),
    (101, 'pH', TIMESTAMP '2026-11-30 08:15:00', 6.5500),
    (102, 'Temperatura', TIMESTAMP '2026-11-30 08:15:00', 37.4000),
    (103, 'Oxigênio Dissolvido', TIMESTAMP '2026-11-30 08:15:00', 42.0000),
    (104, 'Vazão', TIMESTAMP '2026-11-30 08:15:00', 2.2000),
    (101, 'pH', TIMESTAMP '2026-11-30 08:30:00', 7.3500),
    (102, 'Temperatura', TIMESTAMP '2026-11-30 08:30:00', 37.8000),
    (103, 'Oxigênio Dissolvido', TIMESTAMP '2026-11-30 08:30:00', 38.0000),
    (104, 'Vazão', TIMESTAMP '2026-11-30 08:30:00', 1.9000),
    (201, 'pH', TIMESTAMP '2026-11-21 08:00:00', 7.0000),
    (202, 'Temperatura', TIMESTAMP '2026-11-21 08:00:00', 30.0000),
    (201, 'pH', TIMESTAMP '2026-11-21 08:15:00', 7.1000),
    (202, 'Temperatura', TIMESTAMP '2026-11-21 08:15:00', 30.2000);
