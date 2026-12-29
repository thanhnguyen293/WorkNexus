// Starts the MCP server over stdio and calls each tool once. Usage: node test/mcp-smoke.mjs [conversation]
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js';

const transport = new StdioClientTransport({ command: process.execPath, args: [process.env.MCP_SERVER ?? 'src/server.js'], env: process.env });
const client = new Client({ name: 'smoke', version: '0' });
await client.connect(transport);
console.log('tools:', (await client.listTools()).tools.map((t) => t.name).join(', '));
const call = async (name, args) => {
  const r = await client.callTool({ name, arguments: args });
  const text = r.content[0].text;
  console.log(`\n${name} ${JSON.stringify(args)} -> ${r.isError ? 'ERROR ' : ''}${text.length} chars`);
  return r.isError ? text : JSON.parse(text);
};
const zl = await call('list_conversations', { app: 'zentao', limit: 3 });
console.log(typeof zl === 'string' ? zl : { source: zl.source, newest: zl.newestMessageInCache, chats: zl.conversations.map((c) => c.name) });
const zs = await call('search_messages', { app: 'zentao', query: 'build', limit: 2 });
console.log(typeof zs === 'string' ? zs : { total: zs.total });
await client.close();
