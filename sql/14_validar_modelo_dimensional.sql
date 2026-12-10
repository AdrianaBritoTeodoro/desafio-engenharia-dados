-- Validar volume do modelo dimensional

SELECT 'dim_associado' AS tabela, COUNT(*) AS quantidade
FROM dw.dim_associado

UNION ALL

SELECT 'dim_agencia', COUNT(*)
FROM dw.dim_agencia

UNION ALL

SELECT 'dim_cartao', COUNT(*)
FROM dw.dim_cartao

UNION ALL

SELECT 'dim_tempo', COUNT(*)
FROM dw.dim_tempo

UNION ALL

SELECT 'dim_modalidade', COUNT(*)
FROM dw.dim_modalidade

UNION ALL

SELECT 'fato_transacoes', COUNT(*)
FROM dw.fato_transacoes;

-- Reconciliar a camada trusted com o modelo dimensional

WITH trusted AS (
    SELECT
        COUNT(*) AS quantidade,
        SUM(vlr_transacao) AS valor
    FROM db_cartoes.transacoes
),

dimensional AS (
    SELECT
        COUNT(*) AS quantidade,
        SUM(vlr_transacao) AS valor
    FROM dw.fato_transacoes
)

SELECT
    t.quantidade AS qtd_trusted,
    d.quantidade AS qtd_dimensional,
    d.quantidade - t.quantidade AS diferenca_quantidade,
    t.valor AS valor_trusted,
    d.valor AS valor_dimensional,
    d.valor - t.valor AS diferenca_valor
FROM trusted t
CROSS JOIN dimensional d;

-- Validar integridade referencial da tabela fato

SELECT
    COUNT(*) FILTER (
        WHERE a.id_associado IS NULL
    ) AS sem_associado,

    COUNT(*) FILTER (
        WHERE ag.id_agencia IS NULL
    ) AS sem_agencia,

    COUNT(*) FILTER (
        WHERE c.id_cartao IS NULL
    ) AS sem_cartao,

    COUNT(*) FILTER (
        WHERE dt.id_tempo IS NULL
    ) AS sem_tempo,

    COUNT(*) FILTER (
        WHERE m.id_modalidade IS NULL
    ) AS sem_modalidade

FROM dw.fato_transacoes f

LEFT JOIN dw.dim_associado a
    ON f.id_associado = a.id_associado

LEFT JOIN dw.dim_agencia ag
    ON f.id_agencia = ag.id_agencia

LEFT JOIN dw.dim_cartao c
    ON f.id_cartao = c.id_cartao

LEFT JOIN dw.dim_tempo dt
    ON f.id_tempo = dt.id_tempo

LEFT JOIN dw.dim_modalidade m
    ON f.id_modalidade = m.id_modalidade;

-- Validar granularidade da tabela fato

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT id_transacao) AS transacoes_distintas,
    SUM(qtd_transacao) AS quantidade_transacoes
FROM dw.fato_transacoes;