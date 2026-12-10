-- Criação das tabelas da camada trusted

BEGIN;

-- Tabela associado

CREATE TABLE db_pessoa.associado (
    num_cpf_cnpj VARCHAR(32),
    des_nome_associado TEXT NOT NULL,
    dat_associacao DATE NOT NULL,
    cod_faixa_renda TEXT NOT NULL,
    des_faixa_renda TEXT NOT NULL,

    CONSTRAINT pk_associado
        PRIMARY KEY (num_cpf_cnpj)
);

-- Tabela agência

CREATE TABLE db_entidade.agencia (
    cod_cooperativa VARCHAR(4),
    des_nome_cooperativa TEXT NOT NULL,
    cod_agencia VARCHAR(10),
    des_nome_agencia TEXT NOT NULL,

    CONSTRAINT pk_agencia
        PRIMARY KEY (cod_cooperativa, cod_agencia),

    CONSTRAINT ck_agencia_cooperativa
        CHECK (cod_cooperativa ~ '^[0-9]{4}$')
);

-- Tabela transações

CREATE TABLE db_cartoes.transacoes (
    id_transacao BIGINT GENERATED ALWAYS AS IDENTITY,
    num_cpf_cnpj VARCHAR(32) NOT NULL,
    cod_cooperativa VARCHAR(4) NOT NULL,
    cod_agencia VARCHAR(10) NOT NULL,
    cod_conta VARCHAR(30) NOT NULL,
    num_plastico VARCHAR(30) NOT NULL,
    dat_transacao TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    vlr_transacao NUMERIC(18,2) NOT NULL,
    nom_modalidade VARCHAR(10) NOT NULL,
    nom_cidade_estabelecimento VARCHAR(150),

    CONSTRAINT pk_transacoes
        PRIMARY KEY (id_transacao),

    CONSTRAINT fk_transacoes_associado
        FOREIGN KEY (num_cpf_cnpj)
        REFERENCES db_pessoa.associado (num_cpf_cnpj),

    CONSTRAINT fk_transacoes_agencia
        FOREIGN KEY (cod_cooperativa, cod_agencia)
        REFERENCES db_entidade.agencia (
            cod_cooperativa,
            cod_agencia
        ),

    CONSTRAINT ck_transacoes_cooperativa
        CHECK (cod_cooperativa ~ '^[0-9]{4}$'),

    CONSTRAINT ck_transacoes_modalidade
        CHECK (nom_modalidade IN ('CREDITO', 'DEBITO'))
);

-- Criação dos índices

CREATE INDEX idx_transacoes_agencia
    ON db_cartoes.transacoes (
        cod_cooperativa,
        cod_agencia
    );

CREATE INDEX idx_transacoes_associado
    ON db_cartoes.transacoes (num_cpf_cnpj);

CREATE INDEX idx_transacoes_data
    ON db_cartoes.transacoes (dat_transacao);

COMMIT;