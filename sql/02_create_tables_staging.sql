-- Criação das tabelas da camada staging

BEGIN;

CREATE TABLE staging.associado (
    num_cpf_cnpj TEXT,
    des_nome_associado TEXT,
    dat_associacao TEXT,
    cod_faixa_renda TEXT,
    des_faixa_renda TEXT
);

CREATE TABLE staging.agencia (
    cod_cooperativa TEXT,
    des_nome_cooperativa TEXT,
    cod_agencia TEXT,
    des_nome_agencia TEXT
);

CREATE TABLE staging.transacoes (
    num_cpf_cnpj TEXT,
    cod_cooperativa TEXT,
    cod_agencia TEXT,
    cod_conta TEXT,
    num_plastico TEXT,
    dat_transacao TEXT,
    vlr_transacao TEXT,
    nom_modalidade TEXT,
    nom_cidade_estabelecimento TEXT
);

COMMIT;