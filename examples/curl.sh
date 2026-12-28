#!/usr/bin/env bash
# Llamadas al MCP de ENTIA. Las dos primeras no necesitan clave.
# Con ENTIA_API_KEY definida se hace además una consulta de verify_company (0,05 €, o gratis dentro de las 50 primeras).
set -euo pipefail

MCP=https://mcp.entia.systems/mcp

rpc() {
  local body="$1"
  shift
  curl -s -X POST "$MCP" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    "$@" -d "$body" | python3 -m json.tool
}

echo "=== tools/list ==="
rpc '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'

echo "=== coverage_and_prices (gratis) ==="
rpc '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"coverage_and_prices","arguments":{"country":"ES"}}}'

if [ -n "${ENTIA_API_KEY:-}" ]; then
  echo "=== verify_company (0,05 € si la empresa se encuentra) ==="
  rpc '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"verify_company","arguments":{"country":"ES","company_id":"A28015865"}}}' \
    -H "X-ENTIA-Key: $ENTIA_API_KEY"
else
  echo "Define ENTIA_API_KEY para probar verify_company. Clave: https://entia.systems/mcp-setup"
fi
