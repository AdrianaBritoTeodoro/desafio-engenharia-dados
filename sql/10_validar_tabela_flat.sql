-- Validar volume e granularidade da tabela flat

SELECT
    (SELECT COUNT(*) FROM db_pessoa.associado) AS total_origem,
    COUNT(*) AS total_flat,
    COUNT(DISTINCT num_cpf_cnpj) AS associados_distintos,
    COUNT(*) - COUNT(num_cpf_cnpj) AS chaves_nulas
FROM analytics.flat_associado;

-- Consolidar os indicadores da tabela flat

SELECT
    COUNT(*) AS total_associados,
    COUNT(*) FILTER (WHERE flg_frequente) AS frequentes,
    COUNT(*) FILTER (WHERE flg_ativo_credito) AS ativos_credito,
    COUNT(*) FILTER (WHERE flg_ativo_debito) AS ativos_debito,
    COUNT(*) FILTER (
        WHERE flg_frequente IS NULL
           OR flg_ativo_credito IS NULL
           OR flg_ativo_debito IS NULL
    ) AS indicadores_nulos
FROM analytics.flat_associado;

-- Validar os indicadores com base nas transações

WITH validacao AS (
    SELECT
        num_cpf_cnpj,

        (
            COUNT(*) FILTER (
                WHERE dat_transacao >= '2025-11-01'
                  AND dat_transacao < '2025-12-01'
            ) > 0
            AND
            COUNT(*) FILTER (
                WHERE dat_transacao >= '2025-12-01'
                  AND dat_transacao < '2026-01-01'
            ) > 0
            AND
            COUNT(*) FILTER (
                WHERE dat_transacao >= '2026-01-01'
                  AND dat_transacao < '2026-02-01'
            ) > 0
        ) AS frequente,

        COUNT(*) FILTER (
            WHERE nom_modalidade = 'CREDITO'
        ) > 0 AS ativo_credito,

        COUNT(*) FILTER (
            WHERE nom_modalidade = 'DEBITO'
        ) > 0 AS ativo_debito

    FROM db_cartoes.transacoes
    WHERE dat_transacao >= '2025-11-01'
      AND dat_transacao < '2026-02-01'
    GROUP BY num_cpf_cnpj
)

SELECT
    COUNT(*) FILTER (
        WHERE f.flg_frequente IS DISTINCT FROM
              COALESCE(v.frequente, FALSE)
    ) AS divergencias_frequencia,

    COUNT(*) FILTER (
        WHERE f.flg_ativo_credito IS DISTINCT FROM
              COALESCE(v.ativo_credito, FALSE)
    ) AS divergencias_credito,

    COUNT(*) FILTER (
        WHERE f.flg_ativo_debito IS DISTINCT FROM
              COALESCE(v.ativo_debito, FALSE)
    ) AS divergencias_debito

FROM analytics.flat_associado f
LEFT JOIN validacao v
    ON f.num_cpf_cnpj = v.num_cpf_cnpj;