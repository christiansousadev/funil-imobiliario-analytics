SELECT mes::date AS mes, canal::text AS canal, valor::numeric(14,2) AS valor
FROM {{ ref('investimentos') }}
