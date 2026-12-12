SELECT canal, captacoes, vendas, conversao_pct FROM painel.funil_por_canal
WHERE 1=1 [[AND mes = {{mes}}]] [[AND canal = {{canal}}]] ORDER BY conversao_pct DESC
