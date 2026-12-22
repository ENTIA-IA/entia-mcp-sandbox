#!/usr/bin/env bash
# Llamadas al MCP de ENTIA. Las dos primeras no necesitan clave.
# Con ENTIA_API_KEY definida se hace además una consulta de pago (0,05 €).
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

echo "=== cobertura (gratis) ==="
rpc '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"cobertura","arguments":{"pais":"ES"}}}'

if [ -n "${ENTIA_API_KEY:-}" ]; then
  echo "=== verificar_empresa (0,05 € si la empresa se encuentra) ==="
  rpc '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"verificar_empresa","arguments":{"nif":"A28015865"}}}' \
    -H "X-ENTIA-Key: $ENTIA_API_KEY"
else
  echo "Define ENTIA_API_KEY para probar verificar_empresa. Clave: https://entia.systems/mcp-setup"
fi
