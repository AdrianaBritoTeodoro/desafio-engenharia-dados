-- Validar definições das chaves primárias e estrangeiras

SELECT
    n.nspname AS schema_name,
    t.relname AS table_name,
    c.conname AS constraint_name,
    pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint c

JOIN pg_class t
    ON t.oid = c.conrelid

JOIN pg_namespace n
    ON n.oid = t.relnamespace

WHERE n.nspname IN (
    'db_pessoa',
    'db_entidade',
    'db_cartoes'
)
AND c.contype IN ('p', 'f')

ORDER BY
    n.nspname,
    t.relname,
    c.contype,
    c.conname;