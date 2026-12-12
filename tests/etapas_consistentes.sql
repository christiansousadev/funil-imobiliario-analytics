SELECT * FROM {{ ref('funil_por_canal') }}
WHERE vendas>propostas OR propostas>visitas OR visitas>captacoes
   OR (vendas=0 AND custo_por_venda IS NOT NULL)
