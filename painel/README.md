# Set up the Metabase dashboard

[![Ler em português (PT-BR)](../docs/readme-pt-br.svg)](README.pt-BR.md)

Follow the [project quick start](../README.md) to load the data, then create a local administrator in [Metabase](http://127.0.0.1:3000). Choose either setup method below.

![Completed dashboard with the April cohort and both acquisition channels](funil-abril.png)

## Option 1 · Local API

Use Python 3.12 on the host. From the repository root, replace the example address with the email used for your local administrator.

~~~powershell
python painel/montar.py --usuario admin@example.test
~~~

[The setup script](montar.py) prompts for your password in the terminal. It registers the read-only source, creates three questions in **Demonstração de aquisição imobiliária** and prints the dashboard URL. Rerunning it reuses existing objects.

If you changed the reader password in `.env`, set the same `LEITOR_PASSWORD` in the terminal environment. For a different port, append `--url http://127.0.0.1:PORT` with the actual port number.

## Option 2 · Manual setup

1. Add a PostgreSQL connection named **Funil** with host `db`, port `5432`, database `analitico`, username `leitor_painel` and the Compose reader password. This local connection uses the internal Compose network without SSL.
2. Wait for the two tables in schema `painel` to appear. Create a native SQL question for each file below. Set `mes` as a basic date variable and `canal` as a basic text variable. Leaving a filter blank skips its optional SQL clause.
3. Save the questions in the local collection, create **Aquisição imobiliária** and add the cards. Connect both dashboard filters to each card's variables.

| Query | Card title in the demo | Display |
|---|---|---|
| [conversao.sql](conversao.sql) | Conversão por canal | Horizontal bars, 0–100 scale |
| [etapas.sql](etapas.sql) | Etapas do funil | Funnel or bars in query order |
| [custo.sql](custo.sql) | Investimento e custo por venda | Table with amounts in BRL |

Select April 1, 2026 in the month filter. Expect 6 leads, 4 visits, 3 proposals and 2 sales. Filter to **Portal Aurora** and verify R$300 per sale. The PostgreSQL volume retains the questions and dashboard configuration.

---

[**Developer Christian Sousa**](https://christiansousa.dev)
