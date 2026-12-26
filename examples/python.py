"""Cliente mínimo del MCP de ENTIA en Python 3 (urllib, sin dependencias).

Con ENTIA_API_KEY definida se hace además una consulta de verify_company (0,05 €, o gratis dentro de las 50 primeras).
"""
import json
import os
import urllib.request

MCP = "https://mcp.entia.systems/mcp"
KEY = os.environ.get("ENTIA_API_KEY")


def call(name, arguments):
    headers = {
        "Content-Type": "application/json",
        "Accept": "application/json, text/event-stream",
        "User-Agent": "entia-mcp-sandbox",
    }
    if KEY:
        headers["X-ENTIA-Key"] = KEY
    body = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {"name": name, "arguments": arguments},
    }
    request = urllib.request.Request(MCP, json.dumps(body).encode(), headers)
    with urllib.request.urlopen(request, timeout=30) as response:
        rpc = json.load(response)
    if "error" in rpc:
        raise RuntimeError(rpc["error"]["message"])
    text = rpc["result"]["content"][0]["text"]
    if rpc["result"].get("isError"):
        raise RuntimeError(text)
    return json.loads(text)


if __name__ == "__main__":
    print(json.dumps(call("coverage_and_prices", {"country": "ES"}), indent=2, ensure_ascii=False))
    if KEY:
        print(json.dumps(call("verify_company", {"country": "ES", "company_id": "A28015865"}), indent=2, ensure_ascii=False))
    else:
        print("Define ENTIA_API_KEY para probar verify_company. Clave: https://entia.systems/mcp-setup")
