WITH contagens AS (
    SELECT mes, canal, corte, COUNT(*) AS captacoes, COUNT(visita) AS visitas,
           COUNT(proposta) AS propostas, COUNT(venda) AS vendas
    FROM {{ ref('oportunidade_etapas') }} GROUP BY mes, canal, corte
)
SELECT c.*, i.valor AS investimento, ROUND(100.0*c.vendas/NULLIF(c.captacoes,0),2) AS conversao_pct,
       ROUND(i.valor/NULLIF(c.vendas,0),2) AS custo_por_venda
FROM contagens c LEFT JOIN {{ ref('stg_investimentos') }} i USING (mes,canal)
