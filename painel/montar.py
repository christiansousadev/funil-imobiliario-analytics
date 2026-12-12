"""Instala as três perguntas de exemplo em uma instância local do Metabase 0.54."""
import argparse
import getpass
import json
import os
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen
from uuid import NAMESPACE_DNS, uuid5

PASTA = Path(__file__).parent
PERGUNTAS = [("Conversão por canal", "conversao", "row"),
             ("Etapas do funil", "etapas", "bar"),
             ("Investimento e custo por venda", "custo", "table")]


class Metabase:
    def __init__(self, endereco):
        partes = urlsplit(endereco)
        if partes.scheme not in ("http", "https") or partes.hostname not in ("localhost", "127.0.0.1", "::1"):
            raise ValueError("Informe uma instância Metabase local, por exemplo http://127.0.0.1:3000.")
        self.endereco = endereco.rstrip("/")
        self.sessao = None

    def chamar(self, metodo, caminho, dados=None):
        corpo = json.dumps(dados).encode() if dados is not None else None
        headers = {"Content-Type": "application/json"}
        if self.sessao:
            headers["X-Metabase-Session"] = self.sessao
        req = Request(self.endereco + "/api/" + caminho, data=corpo, method=metodo, headers=headers)
        try:
            with urlopen(req, timeout=60) as resposta:
                retorno = resposta.read()
                return json.loads(retorno) if retorno else None
        except HTTPError as erro:
            raise RuntimeError(f"Metabase recusou {metodo} {caminho} (HTTP {erro.code}): {erro.read().decode()[:500]}") from erro


def tags():
    return {k: {"id": str(uuid5(NAMESPACE_DNS, "demo-funil-" + k)), "name": k,
                "display-name": nome, "type": tipo, "required": False}
            for k, nome, tipo in (("mes", "Mês", "date"), ("canal", "Canal", "text"))}


def montar(api, senha_db):
    bancos = api.chamar("GET", "database")["data"]
    fonte = next((b for b in bancos if b["name"] == "Funil"), None)
    if fonte is None:
        fonte = api.chamar("POST", "database", {
            "name": "Funil", "engine": "postgres", "details": {
                "host": "db", "port": 5432, "user": "leitor_painel", "password": senha_db,
                "dbname": "analitico", "ssl": False}})
    colecoes = api.chamar("GET", "collection")
    nome_colecao = "Demonstração de aquisição imobiliária"
    colecao = next((c for c in colecoes if c["name"] == nome_colecao), None)
    if colecao is None:
        colecao = api.chamar("POST", "collection", {"name": nome_colecao, "color": "#397476"})
    itens = api.chamar("GET", f"collection/{colecao['id']}/items")["data"]
    existentes = {(i["model"], i["name"]): i for i in itens}
    cards = []
    for titulo, arquivo, tipo in PERGUNTAS:
        existente = existentes.get(("card", titulo))
        if existente:
            cards.append(existente["id"])
            continue
        sql = (PASTA / f"{arquivo}.sql").read_text(encoding="utf-8")
        visual = {
            "conversao": {"graph.dimensions": ["canal"], "graph.metrics": ["conversao_pct"]},
            "etapas": {"graph.dimensions": ["etapa"], "graph.metrics": ["quantidade"]},
            "custo": {"column_settings": {f'["name","{c}"]': {"number_style": "currency", "currency": "BRL"}
                                         for c in ("investimento", "custo_por_venda")}},
        }[arquivo]
        card = api.chamar("POST", "card", {"name": titulo, "display": tipo, "collection_id": colecao["id"],
                            "visualization_settings": visual,
                            "dataset_query": {"type": "native", "database": fonte["id"],
                                              "native": {"query": sql, "template-tags": tags()}}})
        cards.append(card["id"])
    nome_painel = "Aquisição imobiliária"
    painel = existentes.get(("dashboard", nome_painel))
    if painel is None:
        painel = api.chamar("POST", "dashboard", {"name": nome_painel, "collection_id": colecao["id"]})
    painel = api.chamar("GET", f"dashboard/{painel['id']}")
    atuais = painel["dashcards"]
    usados = {d["card_id"] for d in atuais}
    parametros = list(painel.get("parameters", []))
    for chave, tipo, rotulo in (("mes", "date/single", "Mês"), ("canal", "string/=", "Canal")):
        if all(p["id"] != chave for p in parametros):
            parametros.append({"id": chave, "slug": chave, "type": tipo, "name": rotulo})
    linha = max((d["row"] + d["size_y"] for d in atuais), default=0)
    novos = []
    for indice, card in enumerate(cards):
        if card in usados:
            continue
        novos.append({"id": -1-indice, "card_id": card, "row": linha + 7*(indice//2),
                      "col": (indice%2)*12, "size_x": 12, "size_y": 7,
                      "parameter_mappings": [{"parameter_id": k, "card_id": card,
                                              "target": ["variable", ["template-tag", k]]} for k in ("mes","canal")]})
    if novos:
        api.chamar("PUT", f"dashboard/{painel['id']}", {"parameters": parametros, "dashcards": atuais+novos})
    return painel["id"]


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--url", default="http://127.0.0.1:3000")
    cli.add_argument("--usuario", required=True, help="E-mail do administrador local")
    args = cli.parse_args()
    api = Metabase(args.url)
    senha = os.environ.get("FUNIL_ADMIN_PASSWORD") or getpass.getpass("Senha do administrador local: ")
    api.sessao = api.chamar("POST", "session", {"username": args.usuario, "password": senha})["id"]
    try:
        painel = montar(api, os.environ.get("LEITOR_PASSWORD", "local_leitura_demo"))
        print(f"Painel pronto: {api.endereco}/dashboard/{painel}")
    finally:
        api.chamar("DELETE", "session")


if __name__ == "__main__":
    main()
