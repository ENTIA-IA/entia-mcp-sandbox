# ENTIA MCP Sandbox

Página mínima, sin build, para ver responder al servidor MCP de ENTIA desde el navegador, y ejemplos cortos en curl,
Node.js y Python.

- **Fuente canónica del MCP:** [ENTIA-IA/entia-mcp-server](https://github.com/ENTIA-IA/entia-mcp-server) ·
  [entia.systems/mcp-docs](https://entia.systems/mcp-docs)
- **Precios:** [ai-pricing.json](https://entia.systems/.well-known/ai-pricing.json)
- **Clave:** [entia.systems/mcp-setup](https://entia.systems/mcp-setup)

> Este repositorio es una demo que se actualiza a mano. Si algo no coincide con lo que devuelve `tools/list`, manda
> `tools/list`.

## Qué es

ENTIA comprueba una empresa en su registro oficial antes de que tu agente la contrate, le pague o la recomiende.

```
Endpoint    https://mcp.entia.systems/mcp
Transporte  Streamable HTTP (JSON-RPC 2.0)
Clave       cabecera X-ENTIA-Key, Authorization: Bearer u OAuth 2.1
Sin clave   tools/list y la herramienta cobertura
```

| Herramienta | Qué responde | Precio (Por uso, sin impuestos) |
|---|---|---|
| `cobertura` | Países, identificador que pide cada uno y precios | Gratis, sin clave |
| `verificar_empresa` | Existencia e identidad legal en el registro oficial | 0,05 € |
| `habilitaciones` | Cinco registros autonómicos de España: cooperativas de Andalucía y Galicia, seguridad industrial de Cataluña, empresas instaladoras de Aragón y centros sociales de Madrid | 0,05 € |
| `contratos_y_ayudas` | Contratos públicos y ayudas | 0,10 € |
| `riesgo_sanciones` | Cribado en las listas de la UE, la ONU, OFAC y Reino Unido | 0,25 € |
| `verificar_empresa_registro` | Hoja registral y actos del BORME (España) | 0,50 € |
| `expediente_contraparte` | Todas las comprobaciones en una llamada y un recibo | 1,50 € |
| `vigilar_contraparte` | Avisos diarios sobre una empresa | 0,20 € por empresa y mes |

No hay plan gratuito. Se cobra la consulta con dato; en `riesgo_sanciones`, cada cribado completo.

Se pueden comprobar 16.405.439 empresas en 6 registros nacionales (Francia, Reino Unido, Noruega, España, Estonia e
Irlanda), además de Finlandia y de 3.130.845 entidades con LEI activo. Recuento del 21-12-2026; `cobertura` da la cifra
vigente.

## Probarlo

```bash
curl -s -X POST https://mcp.entia.systems/mcp \
  -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
```

Para la página, abre `index.html` con doble clic o sírvelo con `python3 -m http.server 8000`.

| Fichero | Qué hace |
|---|---|
| [`examples/curl.sh`](./examples/curl.sh) | Lista las herramientas y llama a `cobertura`; con `ENTIA_API_KEY`, también a `verificar_empresa` |
| [`examples/node.mjs`](./examples/node.mjs) | Lo mismo en Node, sin dependencias |
| [`examples/python.py`](./examples/python.py) | Lo mismo en Python, sin dependencias |

## Licencia

El código es MIT. Los **datos** que devuelve el servidor no están cubiertos por esa licencia: ver las
[Condiciones del MCP](https://entia.systems/legal/en/mcp-terms) y la
[política TDM](https://entia.systems/.well-known/tdm-policy.json).
