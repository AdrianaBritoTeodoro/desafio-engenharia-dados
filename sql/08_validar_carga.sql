SELECT
    'associado' AS tabela,
    (SELECT COUNT(*) FROM staging.associado) AS staging,
    (SELECT COUNT(*) FROM db_pessoa.associado) AS trusted

UNION ALL

SELECT
    'agencia',
    (SELECT COUNT(*) FROM staging.agencia),
    (SELECT COUNT(*) FROM db_entidade.agencia)

UNION ALL

SELECT
    'transacoes',
    (SELECT COUNT(*) FROM staging.transacoes),
    (SELECT COUNT(*) FROM db_cartoes.transacoes);

-- Reconciliação financeira entre staging e trusted

WITH valores AS (
    SELECT
        (
            SELECT SUM(
                REPLACE(TRIM(vlr_transacao), ',', '.')::NUMERIC
            )
            FROM staging.transacoes
        ) AS valor_staging,
        (
            SELECT SUM(vlr_transacao)
            FROM db_cartoes.transacoes
        ) AS valor_trusted
)
SELECT
    valor_staging,
    valor_trusted,
    valor_trusted - valor_staging AS diferenca
FROM valores;

-- Validar códigos de cooperativa

SELECT
    'agencia' AS tabela,
    COUNT(*) AS codigos_invalidos
FROM db_entidade.agencia
WHERE cod_cooperativa IS NULL
   OR cod_cooperativa !~ '^[0-9]{4}$'

UNION ALL

SELECT
    'transacoes',
    COUNT(*)
FROM db_cartoes.transacoes
WHERE cod_cooperativa IS NULL
   OR cod_cooperativa !~ '^[0-9]{4}$';

-- Validar modalidades após sanitização

SELECT
    nom_modalidade,
    COUNT(*) AS quantidade
FROM db_cartoes.transacoes
GROUP BY nom_modalidade
ORDER BY quantidade DESC;

-- Validar unicidade e nulidade das chaves primárias

SELECT
    'associado' AS tabela,
    COUNT(*) AS total_registros,
    COUNT(DISTINCT num_cpf_cnpj) AS chaves_distintas,
    COUNT(*) - COUNT(num_cpf_cnpj) AS chaves_nulas
FROM db_pessoa.associado

UNION ALL

SELECT
    'agencia',
    COUNT(*),
    COUNT(DISTINCT (cod_cooperativa, cod_agencia)),
    COUNT(*) FILTER (
        WHERE cod_cooperativa IS NULL
           OR cod_agencia IS NULL
    )
FROM db_entidade.agencia

UNION ALL

SELECT
    'transacoes',
    COUNT(*),
    COUNT(DISTINCT id_transacao),
    COUNT(*) - COUNT(id_transacao)
FROM db_cartoes.transacoes;

-- Validar integridade referencial

SELECT
    'associado' AS relacionamento,
    COUNT(*) AS registros_orfaos
FROM db_cartoes.transacoes t
LEFT JOIN db_pessoa.associado a
    ON t.num_cpf_cnpj = a.num_cpf_cnpj
WHERE a.num_cpf_cnpj IS NULL

UNION ALL

SELECT
    'agencia',
    COUNT(*)
FROM db_cartoes.transacoes t
LEFT JOIN db_entidade.agencia a
    ON t.cod_cooperativa = a.cod_cooperativa
   AND t.cod_agencia = a.cod_agencia
WHERE a.cod_agencia IS NULL;