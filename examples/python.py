#!/usr/bin/env python3
"""Cliente MCP minimo en Python — solo stdlib (urllib), sin dependencias.

    python3 python.py entity_lookup '{"q":"A28015865"}'
    python3 python.py                      # sin argumentos: prueba las 6 abiertas
"""
from __future__ import annotations

import json
import sys
import urllib.request

MCP = "https://mcp.entia.systems/mcp"

OPEN_TOOLS = [
    ("entity_lookup", {"q": "A28015865"}),
    ("search_entities", {"q": "dental", "country": "es", "city": "Madrid", "sector": "dental", "limit": 3}),
    ("verify_vat", {"q": "IE6388047V"}),
    ("get_showcase", {}),
    ("get_platform_stats", {}),
    (
        "get_entia_home",
        {"country": "es", "sector": "dental", "city": "madrid",
         "slug": "albus-dental-studio-dentista-en-mirasierra"},
    ),
]


def call_tool(name: str, args: dict, key: str | None = None) -> dict:
    body = json.dumps({
        "jsonrpc": "2.0", "id": 1, "method": "tools/call",
        "params": {"name": name, "arguments": args},
    }).encode("utf-8")
    headers = {"Content-Type": "application/json"}
    if key:
        headers["X-ENTIA-Key"] = key
    req = urllib.request.Request(MCP, data=body, headers=headers, method="POST")
    with urllib.request.urlopen(req, timeout=20) as resp:
        rpc = json.loads(resp.read())

    if "error" in rpc:
        # Error de PROTOCOLO (tool o argumentos desconocidos).
        raise RuntimeError(f"[{rpc['error']['code']}] {rpc['error']['message']}")

    payload = json.loads(rpc["result"]["content"][0]["text"])
    if rpc["result"].get("isError"):
        # Error de HERRAMIENTA (falta plan, DPA...). HTTP sigue siendo 200:
        # asi lo prescribe la especificacion de MCP para que un modelo lea el
        # error sin salir del protocolo.
        print(f"[tool error] {payload.get('error')}: {payload.get('message')}", file=sys.stderr)
        if payload.get("checkout_url"):
            print(f"  -> {payload['checkout_url']}", file=sys.stderr)
    return payload


def main() -> None:
    if len(sys.argv) > 1:
        name = sys.argv[1]
        args = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
        print(json.dumps(call_tool(name, args), indent=2, ensure_ascii=False))
        return

    for name, args in OPEN_TOOLS:
        print(f"=== {name} ===")
        out = call_tool(name, args)
        text = json.dumps(out, indent=2, ensure_ascii=False)
        print(text[:400] + ("\n...\n" if len(text) > 400 else "\n"))


if __name__ == "__main__":
    main()
