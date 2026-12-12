SELECT * FROM {{ ref('oportunidade_etapas') }}
WHERE (oportunidade_id='B2' AND venda IS NOT NULL)
   OR (corte>='2026-05-01' AND oportunidade_id='A1' AND numero_visitas <> 2)
   OR (oportunidade_id='A4' AND venda >= corte)
