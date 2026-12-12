WITH selecao AS (SELECT * FROM painel.funil_por_canal WHERE 1=1 [[AND mes = {{mes}}]] [[AND canal = {{canal}}]])
SELECT etapa, quantidade FROM (
    SELECT 1 ordem,'Captação' etapa,SUM(captacoes) quantidade FROM selecao UNION ALL
    SELECT 2,'Visita',SUM(visitas) FROM selecao UNION ALL
    SELECT 3,'Proposta',SUM(propostas) FROM selecao UNION ALL
    SELECT 4,'Venda',SUM(vendas) FROM selecao
) etapas ORDER BY ordem
