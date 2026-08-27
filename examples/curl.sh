#!/usr/bin/env bash
# Las seis herramientas MCP de ENTIA que responden sin credencial.
# Cada bloque es la llamada real: cópiala y pégala tal cual.
set -euo pipefail

MCP=https://mcp.entia.systems/mcp

call() {
  local name="$1" args="$2"
  echo "=== $name ==="
  curl -s -X POST "$MCP" \
    -H 'Content-Type: application/json' \
    -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"$name\",\"arguments\":$args}}" \
    | python3 -m json.tool
  echo
}

# 1 · entity_lookup — CIF, NIF, VAT europeo, LEI o nombre de empresa.
call entity_lookup '{"q":"A28015865"}'

# 2 · search_entities — busca por nombre, ciudad, país o sector.
#     "sector" es un vocabulario cerrado con alias: "abogados" se traduce
#     internamente a "legal" y la respuesta lo declara en _meta.
call search_entities '{"q":"dental","country":"es","city":"Madrid","sector":"dental","limit":3}'

# 3 · verify_vat — validación de IVA europeo en tiempo real contra VIES.
#     Nombre y dirección dependen del país: España no los divulga por VIES.
call verify_vat '{"q":"IE6388047V"}'

# 4 · get_showcase — muestra fija del corpus (IBEX 35 + UE). No consume cuota.
call get_showcase '{}'

# 5 · get_platform_stats — tamaño del corpus, reproducible en cada llamada.
call get_platform_stats '{}'

# 6 · get_entia_home — el grafo Schema.org JSON-LD publicado de una entidad.
#     Necesita la ruta exacta (country/sector/city/slug), no un CIF: sale de
#     search_entities.canonical_url o de get_showcase.
call get_entia_home '{"country":"es","sector":"dental","city":"madrid","slug":"albus-dental-studio-dentista-en-mirasierra"}'
