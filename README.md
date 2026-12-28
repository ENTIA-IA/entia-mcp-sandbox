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
Sin clave   tools/list y la herramienta coverage_and_prices
```

| Herramienta | Qué responde | Precio (Por uso, sin impuestos) |
|---|---|---|
| `coverage_and_prices` | Países, identificador que pide cada uno y precios | Gratis, sin clave |
| `verify_company` | Existencia e identidad legal en el registro oficial | 0,05 € |
| `spain_regional_registers` | Cinco registros autonómicos de España: cooperativas de Andalucía y Galicia, seguridad industrial de Cataluña, empresas instaladoras de Aragón y centros sociales de Madrid | 0,05 € |
| `public_contracts_and_grants` | Contratos públicos y ayudas | 0,10 € |
| `screen_sanctions` | Cribado en las listas consolidadas de la UE, la ONU y Reino Unido y en la lista SDN de la OFAC (EE. UU.) | 0,25 € |
| `spain_commercial_registry` | Hoja registral y actos del BORME (España) | 0,50 € |
| `counterparty_due_diligence_report` | Todas las comprobaciones en una llamada y un recibo | 1,50 € |
| `monitor_company` | Avisos diarios sobre una empresa | 0,20 € por empresa y mes |
| `spain_market_report` | Informe de mercado de un grupo empresarial en telecomunicaciones o electricidad, con datos de la CNMC (España) | 9,90 € |

**Las primeras 50 consultas con dato son gratis** para cada cliente, una sola vez, sin tarjeta y con el correo verificado:
[entia.systems/mcp-setup#free](https://entia.systems/mcp-setup#free). El expediente, la vigilancia y el informe de mercado
se pagan siempre. Al acabar las 50 no se cobra nada de forma automática. Después se cobra la consulta con dato; en
`screen_sanctions`, cada cribado completo.

Hasta el 10-01-2027, `verify_company`, `spain_regional_registers` y `public_contracts_and_grants` dan a cada usuario 3
respuestas de prueba en total sin clave.

Los nombres están en inglés desde el 23-12-2026. Los nombres anteriores en español siguen funcionando.

Se pueden comprobar 16.368.122 empresas en 6 registros nacionales (Francia, Reino Unido, Noruega, España, Estonia e
Irlanda), además de Finlandia y de 3.135.115 entidades con LEI activo. Recuento del 24-12-2026; `coverage_and_prices` da la cifra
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
| [`examples/curl.sh`](./examples/curl.sh) | Lista las herramientas y llama a `coverage_and_prices`; con `ENTIA_API_KEY`, también a `verify_company` |
| [`examples/node.mjs`](./examples/node.mjs) | Lo mismo en Node, sin dependencias |
| [`examples/python.py`](./examples/python.py) | Lo mismo en Python, sin dependencias |

## Licencia

El código es MIT. Los **datos** que devuelve el servidor no están cubiertos por esa licencia: ver las
[Condiciones del MCP](https://entia.systems/legal/en/mcp-terms) y la
[política TDM](https://entia.systems/.well-known/tdm-policy.json).
