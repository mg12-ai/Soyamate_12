// AI agent: dispatch suggestions.
// Job: look at orders with status 'placed', check stock and vendor verification, ask Claude to rank/flag them,
// then either call set_order_status (if auto-confirm is on) or write a suggestion to agent_log for the admin.
// TODO: implement with SUPABASE_SERVICE_ROLE_KEY and ANTHROPIC_API_KEY. Run: npm run agent:dispatch
console.log("dispatch agent: not implemented yet");
