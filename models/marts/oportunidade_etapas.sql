WITH parametros AS (
    SELECT '{{ var("corte") }}'::date::timestamp AT TIME ZONE 'UTC' AS corte
), eventos_ate_corte AS (
    SELECT e.* FROM {{ ref('stg_eventos') }} e CROSS JOIN parametros p
    WHERE e.ocorrido_em < p.corte
)
SELECT o.oportunidade_id, o.canal, date_trunc('month',o.captada_em AT TIME ZONE 'UTC')::date AS mes,
       o.captada_em, p.corte, v.visita, v.numero_visitas, prop.proposta, venda.venda
FROM {{ ref('stg_oportunidades') }} o CROSS JOIN parametros p
LEFT JOIN LATERAL (
    SELECT MIN(ocorrido_em) AS visita, COUNT(*) AS numero_visitas
    FROM eventos_ate_corte WHERE oportunidade_id=o.oportunidade_id
      AND etapa='visita' AND ocorrido_em >= o.captada_em
) v ON TRUE
LEFT JOIN LATERAL (
    SELECT MIN(ocorrido_em) AS proposta FROM eventos_ate_corte
    WHERE oportunidade_id=o.oportunidade_id AND etapa='proposta' AND ocorrido_em >= v.visita
) prop ON TRUE
LEFT JOIN LATERAL (
    SELECT MIN(ocorrido_em) AS venda FROM eventos_ate_corte
    WHERE oportunidade_id=o.oportunidade_id AND etapa='venda' AND ocorrido_em >= prop.proposta
) venda ON TRUE
WHERE o.captada_em < p.corte
