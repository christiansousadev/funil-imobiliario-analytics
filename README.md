# Funil imobiliário por canal

Acompanhe seis oportunidades fictícias desde a captação até a venda. A análise combina etapas de CRM e investimento por canal em PostgreSQL, transforma os dados com dbt e disponibiliza medidas de conversão e custo por venda no Metabase local.

## Subir e testar

Com Docker e Compose v2 na raiz deste projeto:

```powershell
docker compose build analytics
docker compose up -d --wait db
docker compose run --rm analytics dbt build --target local
docker compose up -d metabase
```

Abra http://127.0.0.1:3000 e siga [Montar o painel](painel/README.md). Para usar outra porta, ajuste `PORTA_METABASE` em uma cópia de `.env.example`. Os acessos padrão são exclusivos da demonstração local. O banco analítico e o banco de configuração do Metabase são separados. O leitor do painel recebe leitura no esquema analítico final.

`dbt build` carrega os três seeds, cria as tabelas e executa os testes. Para repetir somente a validação, rode `docker compose run --rm analytics dbt test --target local`. Para conferir a consulta pelo terminal:

```powershell
docker compose exec -T db psql -U postgres -d analitico -c "SELECT canal, captacoes, visitas, propostas, vendas, conversao_pct, custo_por_venda FROM painel.funil_por_canal ORDER BY canal"
docker compose exec -T db psql -U postgres -d analitico -c "SELECT oportunidade_id, numero_visitas FROM painel.oportunidade_etapas WHERE numero_visitas > 1"
```

## Referência de abril de 2026

![Painel Metabase de abril com conversão, contagens das etapas e custo por venda](painel/funil-abril.png)

| Canal | Captações | Visitas | Propostas | Vendas | Conversão | Custo por venda |
|---|---:|---:|---:|---:|---:|---:|
| Indicação | 2 | 1 | 1 | 1 | 50% | R$ 40,00 |
| Portal Aurora | 4 | 3 | 2 | 1 | 25% | R$ 300,00 |
| Todos | 6 | 4 | 3 | 2 | 33,33% | R$ 170,00 |

O mês é o da captação. Cada oportunidade entra uma vez por etapa, seguindo a sequência visita, proposta e venda. A1 visitou duas vezes e contribui com apenas uma visita ao funil. B2 tem um evento de venda sem etapas anteriores que não entra na métrica. O investimento é anexado após agregar as oportunidades. Sem vendas, o custo por venda fica indefinido.

A demonstração considera eventos anteriores a 01/05/2026 em UTC. Para um corte exclusivo em 04/05 e o fechamento tardio de A4, execute:

```powershell
docker compose run --rm analytics dbt build --vars "corte: '2026-05-04'"
```

A coorte de abril passa a três vendas, 50% de conversão e R$ 113,33 por venda. Rode novamente `docker compose run --rm analytics dbt build` para restaurar o corte padrão. `docker compose down` encerra os serviços e preserva os volumes.

## Estrutura

Os históricos e gastos inventados estão em `seeds/`. Os modelos de preparação e as tabelas finais ficam em `models/`. Os testes SQL e unitários estão em `tests/`, e `esperado/abril.csv` traz o gabarito. As perguntas do painel estão em `painel/`. Alterações no projeto dbt copiado para a imagem exigem novo `docker compose build analytics`.
