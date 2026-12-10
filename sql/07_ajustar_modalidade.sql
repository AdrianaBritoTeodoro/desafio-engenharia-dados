BEGIN;

ALTER TABLE db_cartoes.transacoes
    DROP CONSTRAINT ck_transacoes_modalidade;

ALTER TABLE db_cartoes.transacoes
    ALTER COLUMN nom_modalidade TYPE VARCHAR(20);

ALTER TABLE db_cartoes.transacoes
    ADD CONSTRAINT ck_transacoes_modalidade
    CHECK (
        nom_modalidade IN (
            'CREDITO',
            'DEBITO',
            'NAO_INFORMADO'
        )
    );

COMMIT;