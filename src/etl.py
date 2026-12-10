from pathlib import Path
from decimal import Decimal
import pandas as pd
from sqlalchemy import text
from conexao import conectar


# Diretório raiz do projeto
PASTA_PROJETO = Path(__file__).resolve().parent.parent


def extrair_dados():

    associado = pd.read_csv(
        PASTA_PROJETO / "db_pessoa.associado.csv",
        sep=";",
        encoding="utf-8-sig",
        dtype=str
    )

    agencia = pd.read_csv(
        PASTA_PROJETO / "db_entidade.agencia.csv",
        sep=";",
        encoding="utf-8-sig",
        dtype=str
    )

    transacoes = pd.read_csv(
        PASTA_PROJETO / "db_cartoes.transacoes.csv",
        sep=";",
        encoding="cp1252",
        dtype=str
    )

    return associado, agencia, transacoes


def transformar_dados(associado, agencia, transacoes):

    # Preservar os dados originais
    associado = associado.copy()
    agencia = agencia.copy()
    transacoes = transacoes.copy()

    # Padronizar códigos de cooperativa
    for df in (agencia, transacoes):
        df["cod_cooperativa"] = (
            df["cod_cooperativa"].str.strip().str.zfill(4)
        )

    # Padronizar modalidades
    modalidades = (
        transacoes["nom_modalidade"]
        .str.strip()
        .str.upper()
        .str.normalize("NFKD")
        .str.encode("ascii", errors="ignore")
        .str.decode("ascii")
    )

    transacoes["nom_modalidade"] = modalidades.where(
        modalidades.isin(["CREDITO", "DEBITO"]),
        "NAO_INFORMADO"
    )

    # Converter datas
    associado["dat_associacao"] = pd.to_datetime(
        associado["dat_associacao"],
        format="%d/%m/%Y"
    ).dt.date

    transacoes["dat_transacao"] = pd.to_datetime(
        transacoes["dat_transacao"],
        format="%d/%m/%Y %H:%M:%S"
    )

    # Converter valores monetários
    transacoes["vlr_transacao"] = (
        transacoes["vlr_transacao"]
        .str.strip()
        .str.replace(",", ".", regex=False)
        .map(Decimal)
    )

    return associado, agencia, transacoes


def validar_dados(associado, agencia, transacoes):

    chave_associado = ["num_cpf_cnpj"]
    chave_agencia = ["cod_cooperativa", "cod_agencia"]

    # Validar chaves primárias
    for df, chave in (
        (associado, chave_associado),
        (agencia, chave_agencia)
    ):
        if df[chave].isna().any().any():
            raise ValueError(f"Chave com valores nulos: {chave}")

        if df.duplicated(subset=chave).any():
            raise ValueError(f"Chave duplicada: {chave}")

    # Validar relacionamento com associado
    sem_associado = (
        ~transacoes["num_cpf_cnpj"]
        .isin(associado["num_cpf_cnpj"])
    ).sum()

    # Validar relacionamento com agência
    agencias_validas = pd.MultiIndex.from_frame(
        agencia[chave_agencia]
    )

    agencias_transacoes = pd.MultiIndex.from_frame(
        transacoes[chave_agencia]
    )

    sem_agencia = (
        ~agencias_transacoes.isin(agencias_validas)
    ).sum()

    print("\nValidação de integridade referencial:")
    print(f"Transações sem associado: {sem_associado}")
    print(f"Transações sem agência: {sem_agencia}")

    if sem_associado > 0 or sem_agencia > 0:
        raise ValueError("Falha na integridade referencial.")

    print("Validação concluída com sucesso.")


def carregar_staging(associado, agencia, transacoes):

    engine = conectar()

    try:
        with engine.begin() as conn:

            # Limpar a staging antes de uma nova carga
            conn.execute(text("""
                TRUNCATE TABLE
                    staging.transacoes,
                    staging.associado,
                    staging.agencia
            """))

            # Carregar os dados originais
            for nome, df in (
                ("associado", associado),
                ("agencia", agencia),
                ("transacoes", transacoes)
            ):
                df.to_sql(
                    name=nome,
                    con=conn,
                    schema="staging",
                    if_exists="append",
                    index=False,
                    chunksize=1000
                )

                print(f"Staging {nome}: {len(df)} registros.")

        print("\nCarga na staging concluída.")

    finally:
        engine.dispose()
def carregar_trusted(associado, agencia, transacoes):

    engine = conectar()

    try:
        with engine.begin() as conn:

            # Limpar as tabelas antes de uma nova carga
            conn.execute(text("""
                TRUNCATE TABLE
                    db_cartoes.transacoes,
                    db_pessoa.associado,
                    db_entidade.agencia
                RESTART IDENTITY
            """))

            # Carregar os dados tratados
            for schema, tabela, df in (
                ("db_pessoa", "associado", associado),
                ("db_entidade", "agencia", agencia),
                ("db_cartoes", "transacoes", transacoes)
            ):
                df.to_sql(
                    name=tabela,
                    con=conn,
                    schema=schema,
                    if_exists="append",
                    index=False,
                    chunksize=1000
                )

                print(f"Trusted {tabela}: {len(df)} registros.")

        print("\nCarga na trusted concluída.")

    finally:
        engine.dispose()

if __name__ == "__main__":

    associado, agencia, transacoes = extrair_dados()

    print("Extração concluída.")
    print(f"Associados: {len(associado)}")
    print(f"Agências: {len(agencia)}")
    print(f"Transações: {len(transacoes)}")

    associado_tratado, agencia_tratada, transacoes_tratadas = (
        transformar_dados(associado, agencia, transacoes)
    )

    print("\nTransformação concluída.")

    print("\nComprimento dos códigos de cooperativa:")
    print(agencia_tratada["cod_cooperativa"].str.len().value_counts())
    print(transacoes_tratadas["cod_cooperativa"].str.len().value_counts())

    print("\nModalidades após tratamento:")
    print(transacoes_tratadas["nom_modalidade"].value_counts())

    print("\nTotal de transações:")
    print(len(transacoes_tratadas))

    print("\nValor total das transações:")
    print(transacoes_tratadas["vlr_transacao"].sum())

    validar_dados(
        associado_tratado,
        agencia_tratada,
        transacoes_tratadas
    )

    carregar_staging(
        associado,
        agencia,
        transacoes
    )

    carregar_staging(
        associado,
        agencia,
        transacoes
    )

    carregar_trusted(
        associado_tratado,
        agencia_tratada,
        transacoes_tratadas
    )