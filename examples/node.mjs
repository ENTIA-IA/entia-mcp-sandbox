#!/usr/bin/env node
// Cliente MCP mínimo en Node.js — sin dependencias, `fetch` nativo (Node 18+).
//
//   node node.mjs entity_lookup '{"q":"A28015865"}'
//   node node.mjs                       # sin argumentos: prueba las 6 abiertas

const MCP = "https://mcp.entia.systems/mcp";

async function callTool(name, args, key) {
  const headers = { "Content-Type": "application/json" };
  if (key) headers["X-ENTIA-Key"] = key;
  const res = await fetch(MCP, {
    method: "POST",
    headers,
    body: JSON.stringify({
      jsonrpc: "2.0",
      id: 1,
      method: "tools/call",
      params: { name, arguments: args },
    }),
  });
  const rpc = await res.json();
  if (rpc.error) {
    // Error de PROTOCOLO (tool/argumentos desconocidos). Distinto del error de
    // negocio de abajo, que viaja dentro de un result correcto.
    throw new Error(`[${rpc.error.code}] ${rpc.error.message}`);
  }
  const payload = JSON.parse(rpc.result.content[0].text);
  if (rpc.result.isError) {
    // Error de HERRAMIENTA (falta plan, DPA, etc.). HTTP puede seguir siendo
    // 200: así lo prescribe la especificación de MCP para que un modelo lea
    // el error sin salir del protocolo.
    console.error(`[tool error] ${payload.error}: ${payload.message}`);
    if (payload.checkout_url) console.error(`  -> ${payload.checkout_url}`);
    return payload;
  }
  return payload;
}

const OPEN_TOOLS = [
  ["entity_lookup", { q: "A28015865" }],
  ["search_entities", { q: "dental", country: "es", city: "Madrid", sector: "dental", limit: 3 }],
  ["verify_vat", { q: "IE6388047V" }],
  ["get_showcase", {}],
  ["get_platform_stats", {}],
  ["get_entia_home", { country: "es", sector: "dental", city: "madrid", slug: "albus-dental-studio-dentista-en-mirasierra" }],
];

async function main() {
  const [name, argsJson] = process.argv.slice(2);
  if (name) {
    const args = argsJson ? JSON.parse(argsJson) : {};
    const out = await callTool(name, args);
    console.log(JSON.stringify(out, null, 2));
    return;
  }
  for (const [tool, args] of OPEN_TOOLS) {
    console.log(`=== ${tool} ===`);
    const out = await callTool(tool, args);
    console.log(JSON.stringify(out, null, 2).slice(0, 400) + "\n...\n");
  }
}

main().catch((err) => {
  console.error(err.message);
  process.exit(1);
});
