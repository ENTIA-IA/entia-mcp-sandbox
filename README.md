# ENTIA MCP Sandbox

Un sandbox mínimo, sin build, para probar el servidor MCP y la API REST de
ENTIA en cinco minutos. Sin registro para las herramientas abiertas.

- **Sandbox interactivo:** [`index.html`](./index.html) — página estática de
  una sola pieza, sin dependencias, que llama en vivo al servidor MCP real
  desde tu navegador. Ábrela localmente o publícala donde quieras.
- **Referencia completa (fuente de verdad):**
  [entia.systems/mcp-docs](https://entia.systems/mcp-docs) ·
  [entia.systems/api-reference](https://entia.systems/api-reference)
- **Ejemplos ejecutables:** [`examples/`](./examples) en curl, Node.js y
  Python — cópialos y ejecútalos tal cual.

> Este repositorio es una demo. La documentación oficial y con vigencia
> garantizada vive en las dos URL de arriba; ahí se genera automáticamente
> desde el código del servidor y no puede quedar desactualizada, porque el
> propio build aborta si el HTML dejaría de coincidir con lo que sirve
> `tools/list`. Este sandbox se actualiza a mano y puede caducar antes.

## Qué es ENTIA MCP

Un servidor [Model Context Protocol](https://modelcontextprotocol.io) —
JSON-RPC 2.0 sobre HTTP — que resuelve identidad empresarial europea contra
registros oficiales: boletín mercantil español, Companies House británico,
SIRENE francés, registro empresarial estonio, Brønnøysund noruego, y a nivel
europeo el sistema VIES de IVA y el identificador LEI.

```
Endpoint    https://mcp.entia.systems/mcp
Protocolo   JSON-RPC 2.0, revisión 2024-11-05 (no se negocia)
Auth        cabecera X-ENTIA-Key, o Authorization: Bearer, o OAuth 2.1 con
            registro dinámico de cliente — o ninguna: 6 de las 12
            herramientas responden sin credencial
```

Doce herramientas de solo lectura. Seis de ellas no necesitan clave:
`entity_lookup`, `search_entities`, `verify_vat`, `get_showcase`,
`get_platform_stats`, `get_entia_home`. Las otras seis (`zone_profile`,
`get_competitors`, `get_full_dossier`, `run_risk_audit`,
`get_entity_home_projection`, `professional_lookup`) se abren por plan —
detalle completo, con qué tier abre cada una, en la
[referencia](https://entia.systems/mcp-docs#pricing).

## Empezar en 30 segundos

Sin instalar nada, con `curl`:

```bash
curl -s -X POST https://mcp.entia.systems/mcp \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
```

Esa llamada es la autoridad sobre este repositorio: si algo de aquí no
coincide con lo que devuelve, manda ella.

Con un cliente MCP (Claude Desktop, Cursor, Windsurf, cualquiera que hable el
protocolo), la configuración es una URL:

```json
{ "mcpServers": { "entia": { "url": "https://mcp.entia.systems/mcp" } } }
```

## Este sandbox

`index.html` no tiene backend ni build: es HTML + JavaScript plano que llama
directamente a `https://mcp.entia.systems/mcp` desde tu navegador (el
servidor permite CORS abierto en ese endpoint — verificado, no supuesto).
Ábrelo con doble clic o sírvelo con cualquier servidor estático:

```bash
python3 -m http.server 8000
# abre http://localhost:8000
```

Deja escribir un CIF, un VAT europeo o un nombre de empresa, elige una de las
seis herramientas abiertas, y muestra la respuesta real, tal cual la sirve el
servidor — sin capa intermedia que la reformatee.

## Ejemplos

Ver [`examples/`](./examples). Cada uno hace la misma llamada
(`entity_lookup` sobre Telefónica, `A28015865`) en un lenguaje distinto, para
que copiar y pegar funcione a la primera.

| Fichero | Qué hace |
|---|---|
| [`examples/curl.sh`](./examples/curl.sh) | Las seis herramientas abiertas, una llamada cada una |
| [`examples/node.mjs`](./examples/node.mjs) | Cliente mínimo en Node (`fetch` nativo, sin dependencias) |
| [`examples/python.py`](./examples/python.py) | Cliente mínimo en Python (`urllib`, sin dependencias) |

## Lo que hay que saber antes de integrar de verdad

Tres cosas que no son obvias y que la referencia completa documenta con
detalle y ejemplo medido:

1. **Una tool con tier insuficiente responde 200, no 402 HTTP.** El error
   comercial (`tier_restricted`, con la URL de compra) viaja dentro del
   cuerpo JSON-RPC, con `isError: true` — así lo prescribe la especificación
   de MCP, para que el modelo pueda leerlo y decidir sin salir del
   protocolo.
2. **`get_full_dossier` no tiene un número fijo de campos.**
   `_meta.fields_populated` se calcula por entidad en cada respuesta.
   Cualquier cifra publicada como constante en cualquier sitio (incluido
   este README si algún día caduca) es una foto de una empresa concreta,
   no una garantía.
3. **Un dato que ENTIA no puede acreditar se sirve como `null` y se
   declara**, nunca se rellena con un valor plausible. Es la diferencia
   entre una API que te da un número y una que te da un número defendible.

Detalle completo, con las trampas de cada una de las doce herramientas y
respuestas reales capturadas contra producción:
**[entia.systems/mcp-docs](https://entia.systems/mcp-docs)**.

## Licencia

El código de este sandbox (`index.html`, `examples/`) es MIT — úsalo,
cópialo, modifícalo sin pedir permiso.

Los **datos** que devuelve el servidor no están cubiertos por esa licencia.
El acceso por API y MCP es para consulta en tiempo de inferencia; la minería
de textos y datos y el entrenamiento de modelos requieren licencia aparte —
ver [`entia-corpus-license-offer.json`](https://entia.systems/.well-known/entia-corpus-license-offer.json)
y la [política TDM](https://entia.systems/.well-known/tdm-policy.json).

## Soporte

- Referencia técnica: [entia.systems/mcp-docs](https://entia.systems/mcp-docs) · [entia.systems/api-reference](https://entia.systems/api-reference)
- Clave gratuita (nivel TRACE, sin tarjeta): [entia.systems/mcp-setup](https://entia.systems/mcp-setup)
- Planes de pago y contacto Enterprise: [fv@entia.systems](mailto:fv@entia.systems)
