SELECT mes, canal FROM {{ ref('stg_investimentos') }} GROUP BY mes, canal
HAVING COUNT(*) <> 1 OR MIN(valor) < 0
