-- Validar constraints da camada trusted

SELECT
    table_schema,
    table_name,
    constraint_name,
    constraint_type
FROM information_schema.table_constraints
WHERE table_schema IN (
    'db_pessoa',
    'db_entidade',
    'db_cartoes'
)
ORDER BY
    table_schema,
    table_name,
    constraint_type,
    constraint_name;