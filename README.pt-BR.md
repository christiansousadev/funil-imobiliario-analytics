# Funil imobiliário por canal de aquisição

[![Read in English](docs/readme-en.svg)](README.md)

Os dois canais geraram uma venda em abril de 2026. Por que uma custou R$ 40 e a outra R$ 300? Este projeto local cruza etapas do CRM e investimento em marketing de seis oportunidades fictícias. O PostgreSQL armazena os dados, o dbt calcula e testa as métricas e o Metabase exibe os resultados.

![Painel de abril no Metabase com conversão por canal, etapas do funil e custo por venda](painel/funil-abril.png)

*Selecione Portal Aurora para ver o custo por venda passar de R$ 170 no consolidado para R$ 300 nesse canal.*

## Preparar os dados e abrir o painel

Use Docker com Compose v2. Execute os comandos no PowerShell na raiz do repositório. Para mudar a porta do computador, ajuste `PORTA_METABASE` em uma cópia local de [.env.example](.env.example) chamada `.env` antes da inicialização.

~~~powershell
docker compose build analytics
docker compose up -d --wait db
docker compose run --rm analytics dbt build --target local
docker compose up -d metabase
~~~

Abra o [Metabase](http://127.0.0.1:3000) após a inicialização. Siga o [guia de montagem](painel/README.pt-BR.md) para criar os cartões pela API local ou pela interface. O leitor pode consultar o esquema analítico final. Os metadados do painel ficam em outro banco. As credenciais servem apenas para esta demonstração local.

## Conferir a coorte de abril

| Canal | Captações | Visitas | Propostas | Vendas | Conversão | Custo por venda |
|---|---:|---:|---:|---:|---:|---:|
| Indicação | 2 | 1 | 1 | 1 | 50% | R$ 40 |
| Portal Aurora | 4 | 3 | 2 | 1 | 25% | R$ 300 |
| Todos | 6 | 4 | 3 | 2 | 33,33% | R$ 170 |

- [Três arquivos CSV](seeds/) fornecem oportunidades, eventos e investimentos. O mês da captação determina a coorte. O corte padrão exclui eventos a partir da meia-noite de 1º de maio de 2026 em UTC.
- [O modelo de etapas](models/marts/oportunidade_etapas.sql) exige uma visita seguida de proposta e venda. A1 visitou duas vezes e entra uma vez nessa etapa. B2 tem uma venda sem etapas anteriores e não conta como conversão.
- [O modelo por canal](models/marts/funil_por_canal.sql) associa o investimento após agregar as oportunidades para evitar duplicação. O custo geral corresponde a R$ 340 divididos por duas vendas. Sem vendas, o custo por venda fica indefinido.

## Verificar no SQL e experimentar um corte posterior

`dbt build` também executa os testes. Para repeti-los e consultar os totais e as visitas repetidas, rode os comandos abaixo. Compare as linhas com [abril.csv](esperado/abril.csv).

~~~powershell
docker compose run --rm analytics dbt test --target local
docker compose exec -T db psql -U postgres -d analitico -c "SELECT canal, captacoes, visitas, propostas, vendas, conversao_pct, custo_por_venda FROM painel.funil_por_canal ORDER BY canal"
docker compose exec -T db psql -U postgres -d analitico -c "SELECT oportunidade_id, numero_visitas FROM painel.oportunidade_etapas WHERE numero_visitas > 1"
~~~

Mova o corte exclusivo para 4 de maio para incluir o fechamento tardio de A4. A coorte de abril chega a três vendas, 50% de conversão e R$ 113,33 por venda. Confira o painel antes de restaurar o corte original com o segundo comando.

~~~powershell
docker compose run --rm analytics dbt build --vars "corte: '2026-05-04'"
docker compose run --rm analytics dbt build
~~~

Reconstrua a imagem `analytics` se editar arquivos copiados para ela. Use `docker compose down` para encerrar os serviços e preservar os volumes.

---

[**Desenvolvedor Christian Sousa**](https://christiansousa.dev)
