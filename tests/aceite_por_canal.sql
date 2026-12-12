{% if var('corte') in ['2026-05-01', '2026-05-04'] %}
WITH esperado(canal,captacoes,visitas,propostas,vendas,investimento,custo_por_venda) AS (
    VALUES ('Indicação',2,1,1,1,40.00,40.00),
           ('Portal Aurora',4,3,2,{{ 1 if var('corte') == '2026-05-01' else 2 }},300.00,
            {{ 300 if var('corte') == '2026-05-01' else 150 }})
), obtido AS (
    SELECT canal,captacoes,visitas,propostas,vendas,investimento,custo_por_venda
    FROM {{ ref('funil_por_canal') }} WHERE mes='2026-04-01'
)
(SELECT * FROM esperado EXCEPT SELECT * FROM obtido)
UNION ALL
(SELECT * FROM obtido EXCEPT SELECT * FROM esperado)
{% else %}
SELECT * FROM {{ ref('funil_por_canal') }} WHERE false
{% endif %}
