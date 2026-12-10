-- Validar índices da camada trusted

SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname IN (
    'db_pessoa',
    'db_entidade',
    'db_cartoes'
)
ORDER BY
    schemaname,
    tablename,
    indexname;