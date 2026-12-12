# Montar o painel no Metabase

## Instalação pela API local

Crie seu administrador no primeiro acesso ao Metabase. Com o banco analítico carregado e Python 3.12 disponível no host, rode a partir da raiz do repositório:

```powershell
python painel/montar.py --usuario seu-email-local@example.test
```

O script pede a senha do administrador no terminal, cadastra a fonte de leitura, cria três perguntas na coleção “Demonstração de aquisição imobiliária” e imprime o endereço do painel. Uma segunda execução reaproveita os objetos existentes. Se você personalizou a senha do leitor em `.env`, defina o mesmo valor em `LEITOR_PASSWORD` no ambiente do terminal. Passe `--url http://127.0.0.1:PORTA` se estiver usando outra porta.

## Montagem manual e filtros

Na primeira visita a http://127.0.0.1:3000 configure o administrador local. Adicione uma fonte PostgreSQL com o nome **Funil**, host `db`, porta `5432`, banco `analitico`, usuário `leitor_painel` e a senha de leitura do Compose. A rede interna entrega a conexão sem SSL. Depois da sincronização, confira as duas tabelas no esquema `painel`.

Crie três perguntas SQL nativas nessa fonte e cole os arquivos desta pasta. Para cada pergunta, configure `mes` como variável simples de data e `canal` como variável simples de texto. A cláusula opcional entre colchetes duplos mantém todos os registros quando o filtro estiver vazio.

| Arquivo | Título | Visualização |
|---|---|---|
| `conversao.sql` | Conversão por canal | Barras horizontais com canal e conversão, exibida em escala 0–100 |
| `etapas.sql` | Etapas do funil | Funil ou barras na ordem definida pela consulta |
| `custo.sql` | Investimento e custo por venda | Tabela com investimento e custo em BRL |

Salve na coleção local e crie o painel “Aquisição imobiliária”. Adicione as três perguntas e conecte os filtros de mês e canal às variáveis de cada cartão. Selecione 01/04/2026 no mês e aguarde 6 captações, 4 visitas, 3 propostas e 2 vendas. Com Portal Aurora o custo por venda será R$ 300,00. O volume PostgreSQL guarda a configuração e as perguntas.
