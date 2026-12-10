import os
from pathlib import Path
from sqlalchemy import create_engine, URL
from dotenv import load_dotenv

load_dotenv(Path.home() / "venvs" / "desafio" / ".env")


def conectar():
    url = URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        host=os.getenv("DB_HOST"),
        port=int(os.getenv("DB_PORT", "5432")),
        database=os.getenv("DB_NAME")
    )

    return create_engine(url)