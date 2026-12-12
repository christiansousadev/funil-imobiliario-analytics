WITH selecao AS (SELECT * FROM painel.funil_por_canal WHERE 1=1 [[AND mes = {{mes}}]] [[AND canal = {{canal}}]])
SELECT SUM(investimento) AS investimento, SUM(vendas) AS vendas,
       ROUND(SUM(investimento)/NULLIF(SUM(vendas),0),2) AS custo_por_venda
FROM selecao
