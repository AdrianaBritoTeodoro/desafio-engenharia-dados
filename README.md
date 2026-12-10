
# Desafio de Engenharia de Dados

Projeto desenvolvido para avaliação técnica em Engenharia de Dados, contemplando três desafios:

- Desenvolvimento de um pipeline ETL.
- Construção de indicadores de negócio em SQL.
- Desenvolvimento de um modelo dimensional.

## Tecnologias utilizadas

- Python 3.12
- Pandas
- PostgreSQL
- SQLAlchemy
- Jupyter Notebook
- Git e GitHub

## Arquitetura

CSV → ETL Python → PostgreSQL (Staging e Trusted) → Analytics e Data Warehouse

## Estrutura do projeto

- `src/`: conexão com o banco e pipeline ETL.
- `sql/`: criação das estruturas, cargas e validações.
- `requirements.txt`: dependências Python.
- `.env.example`: exemplo de configuração da conexão.

## Resultados

- 272 associados.
- 13 agências.
- 20.732 transações processadas.
- 141 associados frequentes.
- 174 associados ativos em crédito.
- 248 associados ativos em débito.
- Reconciliação financeira com diferença de 0,00.
- Modelo dimensional com uma tabela fato e cinco dimensões.

## Segurança dos dados

Os arquivos de origem e as credenciais não são disponibilizados neste repositório.

## Autora

Adriana Brito Pereira
