// Cliente mínimo del MCP de ENTIA en Node 18+ (fetch nativo, sin dependencias).
// Con ENTIA_API_KEY definida se hace además una consulta de pago (0,05 €).
const MCP = "https://mcp.entia.systems/mcp";
const key = process.env.ENTIA_API_KEY;

async function call(name, args) {
  const headers = {
    "Content-Type": "application/json",
    Accept: "application/json, text/event-stream",
  };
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
  if (rpc.error) throw new Error(rpc.error.message);
  const text = rpc.result.content[0].text;
  if (rpc.result.isError) throw new Error(text);
  return JSON.parse(text);
}

console.log(JSON.stringify(await call("cobertura", { pais: "ES" }), null, 2));

if (key) {
  console.log(JSON.stringify(await call("verificar_empresa", { nif: "A28015865" }), null, 2));
} else {
  console.log("Define ENTIA_API_KEY para probar verificar_empresa. Clave: https://entia.systems/mcp-setup");
}
