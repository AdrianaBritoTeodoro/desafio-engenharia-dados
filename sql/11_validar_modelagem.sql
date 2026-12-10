-- Validar a relação entre cartão e conta

SELECT
    num_plastico,
    COUNT(DISTINCT (
        cod_cooperativa,
        cod_agencia,
        cod_conta
    )) AS quantidade_contas
FROM db_cartoes.transacoes
GROUP BY num_plastico
HAVING COUNT(DISTINCT (
    cod_cooperativa,
    cod_agencia,
    cod_conta
)) > 1;