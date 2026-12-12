# Real estate conversion by acquisition channel

[![Ler em português (PT-BR)](docs/readme-pt-br.svg)](README.pt-BR.md)

Both channels generated one sale in April 2026. Why did one cost R$40 and the other R$300? This local analytics project joins CRM milestones with marketing spend for six fictional opportunities. PostgreSQL stores the data, dbt builds and tests the metrics, and Metabase displays them.

![April dashboard in Metabase with channel conversion, funnel counts and cost per sale](painel/funil-abril.png)

*Select Portal Aurora to see the cost per sale rise from R$170 across all channels to R$300 for that channel.*

## Build the dataset and open the dashboard

Use Docker with Compose v2. Run the commands in PowerShell at the repository root. To use a different host port, set `PORTA_METABASE` in a local copy of [.env.example](.env.example) named `.env` before startup.

~~~powershell
docker compose build analytics
docker compose up -d --wait db
docker compose run --rm analytics dbt build --target local
docker compose up -d metabase
~~~

Open [Metabase](http://127.0.0.1:3000) once initialization finishes. Follow the [dashboard setup guide](painel/README.md) to create the cards using the local API or the UI. The reader has SELECT access to the final analytics schema. Dashboard metadata uses a separate database. The credentials are for this local demo only.

## Check the April cohort

| Channel | Leads | Visits | Proposals | Sales | Conversion | Cost per sale |
|---|---:|---:|---:|---:|---:|---:|
| Indicação | 2 | 1 | 1 | 1 | 50% | R$40 |
| Portal Aurora | 4 | 3 | 2 | 1 | 25% | R$300 |
| All channels | 6 | 4 | 3 | 2 | 33.33% | R$170 |

- [Three CSV seeds](seeds/) supply opportunities, events and spend. The acquisition month determines the cohort. The default cutoff excludes events from May 1, 2026 at midnight UTC onward.
- [The stage model](models/marts/oportunidade_etapas.sql) requires a visit followed by a proposal and a sale. A1 visited twice but counts once at that stage. B2 has a sale without prior stages and does not count as a conversion.
- [The channel model](models/marts/funil_por_canal.sql) joins spending after aggregation to avoid duplicating it. Overall cost is R$340 divided by two sales. Cost per sale is undefined when sales are zero.

## Verify in SQL and try a later cutoff

`dbt build` also runs the tests. To repeat them and inspect both the totals and repeated visits, run the following commands. Compare the rows with [abril.csv](esperado/abril.csv).

~~~powershell
docker compose run --rm analytics dbt test --target local
docker compose exec -T db psql -U postgres -d analitico -c "SELECT canal, captacoes, visitas, propostas, vendas, conversao_pct, custo_por_venda FROM painel.funil_por_canal ORDER BY canal"
docker compose exec -T db psql -U postgres -d analitico -c "SELECT oportunidade_id, numero_visitas FROM painel.oportunidade_etapas WHERE numero_visitas > 1"
~~~

Move the exclusive cutoff to May 4 to include A4's late sale. The April cohort reaches three sales, 50% conversion and R$113.33 per sale. Inspect the dashboard before restoring the original cutoff with the second command.

~~~powershell
docker compose run --rm analytics dbt build --vars "corte: '2026-05-04'"
docker compose run --rm analytics dbt build
~~~

Rebuild the `analytics` image if you edit project files copied into it. Use `docker compose down` to stop the services while preserving the volumes.

---

[**Developer Christian Sousa**](https://christiansousa.dev)
