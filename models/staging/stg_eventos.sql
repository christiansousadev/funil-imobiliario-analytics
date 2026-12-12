SELECT evento_id::text AS evento_id, oportunidade_id::text AS oportunidade_id,
       etapa::text AS etapa, ocorrido_em::timestamptz AS ocorrido_em
FROM {{ ref('eventos') }}
