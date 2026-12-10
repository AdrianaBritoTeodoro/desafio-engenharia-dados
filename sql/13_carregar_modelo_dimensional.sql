-- Carga do modelo dimensional

BEGIN;

-- Limpar as tabelas para permitir reprocessamento

TRUNCATE TABLE
    dw.fato_transacoes,
    dw.dim_associado,
    dw.dim_agencia,
    dw.dim_cartao,
    dw.dim_tempo,
    dw.dim_modalidade
RESTART IDENTITY;

-- Carga da dimensão associado

INSERT INTO dw.dim_associado (
    num_cpf_cnpj,
    des_nome_associado,
    dat_associacao,
    cod_faixa_renda,
    des_faixa_renda
)
SELECT
    num_cpf_cnpj,
    des_nome_associado,
    dat_associacao,
    cod_faixa_renda,
    des_faixa_renda
FROM db_pessoa.associado;

-- Carga da dimensão agência

INSERT INTO dw.dim_agencia (
    cod_cooperativa,
    des_nome_cooperativa,
    cod_agencia,
    des_nome_agencia
)
SELECT
    cod_cooperativa,
    des_nome_cooperativa,
    cod_agencia,
    des_nome_agencia
FROM db_entidade.agencia;

-- Carga da dimensão cartão

INSERT INTO dw.dim_cartao (
    num_plastico,
    cod_conta
)
SELECT DISTINCT
    num_plastico,
    cod_conta
FROM db_cartoes.transacoes;

-- Carga da dimensão tempo

INSERT INTO dw.dim_tempo (
    data,
    ano,
    mes,
    dia,
    trimestre
)
SELECT
    d.data,
    EXTRACT(YEAR FROM d.data)::INTEGER,
    EXTRACT(MONTH FROM d.data)::INTEGER,
    EXTRACT(DAY FROM d.data)::INTEGER,
    EXTRACT(QUARTER FROM d.data)::INTEGER
FROM (
    SELECT GENERATE_SERIES(
        MIN(dat_transacao)::DATE,
        MAX(dat_transacao)::DATE,
        INTERVAL '1 day'
    )::DATE AS data
    FROM db_cartoes.transacoes
) d;

-- Carga da dimensão modalidade

INSERT INTO dw.dim_modalidade (
    nom_modalidade
)
SELECT DISTINCT
    nom_modalidade
FROM db_cartoes.transacoes;

-- Carga da fato transações

INSERT INTO dw.fato_transacoes (
    id_transacao,
    id_associado,
    id_agencia,
    id_cartao,
    id_tempo,
    id_modalidade,
    dat_transacao,
    vlr_transacao,
    qtd_transacao,
    nom_cidade_estabelecimento
)
SELECT
    t.id_transacao,
    a.id_associado,
    ag.id_agencia,
    c.id_cartao,
    dt.id_tempo,
    m.id_modalidade,
    t.dat_transacao,
    t.vlr_transacao,
    1,
    t.nom_cidade_estabelecimento

FROM db_cartoes.transacoes t

INNER JOIN dw.dim_associado a
    ON t.num_cpf_cnpj = a.num_cpf_cnpj

INNER JOIN dw.dim_agencia ag
    ON t.cod_cooperativa = ag.cod_cooperativa
   AND t.cod_agencia = ag.cod_agencia

INNER JOIN dw.dim_cartao c
    ON t.num_plastico = c.num_plastico
   AND t.cod_conta = c.cod_conta

INNER JOIN dw.dim_tempo dt
    ON t.dat_transacao::DATE = dt.data

INNER JOIN dw.dim_modalidade m
    ON t.nom_modalidade = m.nom_modalidade;

COMMIT;