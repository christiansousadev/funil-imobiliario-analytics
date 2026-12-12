# Montar o painel no Metabase

[![Read in English](../docs/readme-en.svg)](README.md)

Siga o [guia do projeto](../README.pt-BR.md) para carregar os dados e crie um administrador local no [Metabase](http://127.0.0.1:3000). Escolha um dos dois métodos abaixo.

![Painel concluído com a coorte de abril e os dois canais de aquisição](funil-abril.png)

## Opção 1 · API local

Use Python 3.12 no computador. Na raiz do repositório, substitua o endereço de exemplo pelo e-mail do administrador local.

~~~powershell
python painel/montar.py --usuario admin@example.test
~~~

[O script de montagem](montar.py) pede a senha no terminal. Ele cadastra a fonte de leitura, cria três perguntas na coleção **Demonstração de aquisição imobiliária** e imprime o endereço do painel. Outra execução reaproveita os objetos existentes.

Caso tenha alterado a senha do leitor em `.env`, defina o mesmo `LEITOR_PASSWORD` no ambiente do terminal. Para mudar a porta, acrescente `--url http://127.0.0.1:PORTA` com o número correto.

## Opção 2 · Configuração manual

1. Adicione uma conexão PostgreSQL chamada **Funil** com host `db`, porta `5432`, banco `analitico`, usuário `leitor_painel` e a senha de leitura do Compose. Essa conexão local usa a rede interna do Compose sem SSL.
2. Aguarde as duas tabelas do esquema `painel` aparecerem. Crie uma pergunta SQL nativa por arquivo abaixo. Configure `mes` como variável simples de data e `canal` como variável simples de texto. Um filtro em branco ignora a cláusula SQL opcional.
3. Salve as perguntas na coleção local, crie **Aquisição imobiliária** e adicione os cartões. Conecte os dois filtros do painel às variáveis de cada cartão.

| Consulta | Título na demonstração | Visualização |
|---|---|---|
| [conversao.sql](conversao.sql) | Conversão por canal | Barras horizontais em escala de 0 a 100 |
| [etapas.sql](etapas.sql) | Etapas do funil | Funil ou barras na ordem da consulta |
| [custo.sql](custo.sql) | Investimento e custo por venda | Tabela com valores em reais |

Selecione 1º de abril de 2026 no filtro de mês. Confira 6 captações, 4 visitas, 3 propostas e 2 vendas. Filtre **Portal Aurora** e verifique o custo de R$ 300 por venda. O volume PostgreSQL preserva as perguntas e configurações do painel.

---

[**Desenvolvedor Christian Sousa**](https://christiansousa.dev)
