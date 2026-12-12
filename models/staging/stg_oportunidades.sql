SELECT oportunidade_id::text AS oportunidade_id, canal::text AS canal,
       captada_em::timestamptz AS captada_em
FROM {{ ref('oportunidades') }}
