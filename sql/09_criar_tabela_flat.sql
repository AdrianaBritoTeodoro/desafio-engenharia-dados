-- Construção da tabela flat de indicadores por associado

BEGIN;

DROP TABLE IF EXISTS analytics.flat_associado;

CREATE TABLE analytics.flat_associado AS

WITH referencia AS (
    SELECT MAX(dat_transacao) AS data_referencia
    FROM db_cartoes.transacoes
),

indicadores AS (
    SELECT
        t.num_cpf_cnpj,

        COUNT(DISTINCT DATE_TRUNC('month', t.dat_transacao)) = 3
            AS flg_frequente,

        BOOL_OR(t.nom_modalidade = 'CREDITO')
            AS flg_ativo_credito,

        BOOL_OR(t.nom_modalidade = 'DEBITO')
            AS flg_ativo_debito

    FROM db_cartoes.transacoes t
    CROSS JOIN referencia r

    WHERE t.dat_transacao >=
          DATE_TRUNC('month', r.data_referencia) - INTERVAL '2 months'
      AND t.dat_transacao <= r.data_referencia

    GROUP BY t.num_cpf_cnpj
)

SELECT
    a.num_cpf_cnpj,
    a.des_nome_associado,
    a.dat_associacao,
    a.cod_faixa_renda,
    a.des_faixa_renda,

    COALESCE(i.flg_frequente, FALSE) AS flg_frequente,
    COALESCE(i.flg_ativo_credito, FALSE) AS flg_ativo_credito,
    COALESCE(i.flg_ativo_debito, FALSE) AS flg_ativo_debito

FROM db_pessoa.associado a
LEFT JOIN indicadores i
    ON a.num_cpf_cnpj = i.num_cpf_cnpj;

ALTER TABLE analytics.flat_associado
    ADD CONSTRAINT pk_flat_associado
    PRIMARY KEY (num_cpf_cnpj);

COMMIT;