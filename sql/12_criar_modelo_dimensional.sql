-- Criação do modelo dimensional

BEGIN;

-- Remover tabelas na ordem de dependência

DROP TABLE IF EXISTS dw.fato_transacoes;
DROP TABLE IF EXISTS dw.dim_associado;
DROP TABLE IF EXISTS dw.dim_agencia;
DROP TABLE IF EXISTS dw.dim_cartao;
DROP TABLE IF EXISTS dw.dim_tempo;
DROP TABLE IF EXISTS dw.dim_modalidade;

-- Dimensão associado

CREATE TABLE dw.dim_associado (
    id_associado INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    num_cpf_cnpj VARCHAR(32) NOT NULL UNIQUE,
    des_nome_associado TEXT NOT NULL,
    dat_associacao DATE NOT NULL,
    cod_faixa_renda TEXT NOT NULL,
    des_faixa_renda TEXT NOT NULL
);

-- Dimensão agência

CREATE TABLE dw.dim_agencia (
    id_agencia INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cooperativa VARCHAR(4) NOT NULL,
    des_nome_cooperativa TEXT NOT NULL,
    cod_agencia VARCHAR(10) NOT NULL,
    des_nome_agencia TEXT NOT NULL,

    CONSTRAINT uk_dim_agencia
        UNIQUE (cod_cooperativa, cod_agencia)
);

-- Dimensão cartão

CREATE TABLE dw.dim_cartao (
    id_cartao INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    num_plastico VARCHAR(30) NOT NULL UNIQUE,
    cod_conta VARCHAR(30) NOT NULL
);

-- Dimensão tempo

CREATE TABLE dw.dim_tempo (
    id_tempo INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data DATE NOT NULL UNIQUE,
    ano INTEGER NOT NULL,
    mes INTEGER NOT NULL,
    dia INTEGER NOT NULL,
    trimestre INTEGER NOT NULL
);

-- Dimensão modalidade

CREATE TABLE dw.dim_modalidade (
    id_modalidade INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_modalidade VARCHAR(20) NOT NULL UNIQUE
);

-- Fato transações

CREATE TABLE dw.fato_transacoes (
    id_transacao BIGINT PRIMARY KEY,
    id_associado INTEGER NOT NULL,
    id_agencia INTEGER NOT NULL,
    id_cartao INTEGER NOT NULL,
    id_tempo INTEGER NOT NULL,
    id_modalidade INTEGER NOT NULL,
    dat_transacao TIMESTAMP NOT NULL,
    vlr_transacao NUMERIC(18,2) NOT NULL,
    qtd_transacao INTEGER NOT NULL DEFAULT 1,
    nom_cidade_estabelecimento VARCHAR(150),

    CONSTRAINT fk_fato_associado
        FOREIGN KEY (id_associado)
        REFERENCES dw.dim_associado (id_associado),

    CONSTRAINT fk_fato_agencia
        FOREIGN KEY (id_agencia)
        REFERENCES dw.dim_agencia (id_agencia),

    CONSTRAINT fk_fato_cartao
        FOREIGN KEY (id_cartao)
        REFERENCES dw.dim_cartao (id_cartao),

    CONSTRAINT fk_fato_tempo
        FOREIGN KEY (id_tempo)
        REFERENCES dw.dim_tempo (id_tempo),

    CONSTRAINT fk_fato_modalidade
        FOREIGN KEY (id_modalidade)
        REFERENCES dw.dim_modalidade (id_modalidade)
);

COMMIT;