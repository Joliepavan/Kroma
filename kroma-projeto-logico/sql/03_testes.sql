-- Consulta 1: discrepâncias operacionais por lote e período de fabricação.
SELECT
    f.id_lote,
    f.id_biorreator,
    l.id_leitura,
    s.id_sensor,
    l.parametro_usado,
    l.data_hora,
    l.valor_medido,
    co.min_faixa,
    co.max_faixa
FROM leitura AS l
JOIN sensor AS s
  ON s.id_sensor = l.id_sensor
 AND s.parametro_usado = l.parametro_usado
JOIN fabrica AS f
  ON f.id_biorreator = s.id_biorreator
 AND l.data_hora >= f.data_hora_inicio
 AND l.data_hora <= COALESCE(f.data_hora_fim, NOW())
JOIN condicao_otima AS co
  ON co.id_lote = f.id_lote
 AND co.parametro_usado = l.parametro_usado
WHERE l.valor_medido < co.min_faixa
   OR l.valor_medido > co.max_faixa
ORDER BY f.id_lote, l.data_hora, l.id_leitura;

-- Consulta 2: relatório consolidado de rastreabilidade. Altere o lote solicitado.
WITH lote_selecionado AS (
    SELECT 5001::INTEGER AS id_lote
)
SELECT
    ls.id_lote,
    COALESCE((
        SELECT jsonb_agg(DISTINCT jsonb_build_object(
            'id_biorreator', b.id_biorreator,
            'modelo', b.modelo,
            'capacidade', b.capacidade,
            'material', b.material,
            'data_hora_inicio', f.data_hora_inicio,
            'data_hora_fim', f.data_hora_fim
        ) ORDER BY jsonb_build_object(
            'id_biorreator', b.id_biorreator,
            'modelo', b.modelo,
            'capacidade', b.capacidade,
            'material', b.material,
            'data_hora_inicio', f.data_hora_inicio,
            'data_hora_fim', f.data_hora_fim
        ))
        FROM fabrica AS f
        JOIN biorreator AS b USING (id_biorreator)
        WHERE f.id_lote = ls.id_lote
    ), '[]'::JSONB) AS biorreatores,
    COALESCE((
        SELECT jsonb_agg(cl.cepa ORDER BY cl.cepa)
        FROM cepa_lote AS cl WHERE cl.id_lote = ls.id_lote
    ), '[]'::JSONB) AS cepas,
    COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id_operador', o.id_operador, 'nome', o.nome, 'formacao', o.formacao
        ) ORDER BY o.nome)
        FROM e_conduzido AS ec JOIN operador AS o USING (id_operador)
        WHERE ec.id_lote = ls.id_lote
    ), '[]'::JSONB) AS operadores,
    COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'parametro', co.parametro_usado,
            'min_faixa', co.min_faixa,
            'max_faixa', co.max_faixa
        ) ORDER BY co.parametro_usado)
        FROM condicao_otima AS co WHERE co.id_lote = ls.id_lote
    ), '[]'::JSONB) AS condicoes_otimas,
    COALESCE((
        SELECT jsonb_agg(DISTINCT jsonb_build_object(
            'id_sensor', s.id_sensor,
            'biorreator', s.id_biorreator,
            'parametro', s.parametro_usado,
            'modelo', s.modelo,
            'resolucao', s.resolucao,
            'data_ultima_calibracao', s.data_ultima_calibracao
        ) ORDER BY jsonb_build_object(
            'id_sensor', s.id_sensor,
            'biorreator', s.id_biorreator,
            'parametro', s.parametro_usado,
            'modelo', s.modelo,
            'resolucao', s.resolucao,
            'data_ultima_calibracao', s.data_ultima_calibracao
        ))
        FROM fabrica AS f
        JOIN sensor AS s ON s.id_biorreator = f.id_biorreator
        WHERE f.id_lote = ls.id_lote
    ), '[]'::JSONB) AS sensores,
    COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'parametro', resumo.parametro_usado,
            'quantidade', resumo.quantidade,
            'primeira_leitura', resumo.primeira_leitura,
            'ultima_leitura', resumo.ultima_leitura,
            'valor_minimo', resumo.valor_minimo,
            'valor_maximo', resumo.valor_maximo,
            'media', resumo.media
        ) ORDER BY resumo.parametro_usado)
        FROM (
            SELECT l.parametro_usado, COUNT(*) AS quantidade,
                   MIN(l.data_hora) AS primeira_leitura,
                   MAX(l.data_hora) AS ultima_leitura,
                   MIN(l.valor_medido) AS valor_minimo,
                   MAX(l.valor_medido) AS valor_maximo,
                   AVG(l.valor_medido) AS media
            FROM leitura AS l
            JOIN sensor AS s ON s.id_sensor = l.id_sensor
            JOIN fabrica AS f ON f.id_biorreator = s.id_biorreator
            WHERE f.id_lote = ls.id_lote
              AND l.data_hora >= f.data_hora_inicio
              AND l.data_hora <= COALESCE(f.data_hora_fim, NOW())
            GROUP BY l.parametro_usado
        ) AS resumo
    ), '[]'::JSONB) AS resumo_medicoes
FROM lote_selecionado AS ls;

-- Consulta 3: série temporal de um biorreator em uma janela parametrizável.
WITH parametros AS (
    SELECT 1::INTEGER AS id_biorreator,
           TIMESTAMP '2026-11-30 00:00:00' AS inicio,
           TIMESTAMP '2026-12-01 00:00:00' AS fim
)
SELECT b.id_biorreator, b.modelo AS modelo_biorreator,
       s.id_sensor, l.parametro_usado, l.data_hora, l.valor_medido
FROM parametros AS p
JOIN biorreator AS b ON b.id_biorreator = p.id_biorreator
JOIN sensor AS s ON s.id_biorreator = b.id_biorreator
JOIN leitura AS l ON l.id_sensor = s.id_sensor
                 AND l.parametro_usado = s.parametro_usado
WHERE l.data_hora >= p.inicio AND l.data_hora < p.fim
ORDER BY l.data_hora, s.id_sensor;

-- Testes de integridade: descomente e execute cada INSERT separadamente;
-- cada um deve falhar pela constraint CHECK indicada.
-- INSERT INTO biorreator (id_biorreator, modelo, capacidade, material)
-- VALUES (999, 'Capacidade inválida', 0, 'Aço inoxidável');
-- INSERT INTO condicao_otima (id_lote, parametro_usado, min_faixa, max_faixa)
-- VALUES (5001, 'pH', 8.0000, 7.0000);
-- INSERT INTO fabrica (id_biorreator, id_lote, data_hora_inicio, data_hora_fim)
-- VALUES (1, 5001, TIMESTAMP '2026-11-30 12:00:00', TIMESTAMP '2026-11-30 11:59:00');
