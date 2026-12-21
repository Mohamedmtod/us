import { jsonResponse, verifySessionRequest } from "../../lib/auth.js";

export async function onRequestGet({ request, env }) {
  const configured = Boolean(env && typeof env.PORTAL_PASSWORD === "string" && env.PORTAL_PASSWORD.length > 0);
  if (!configured) {
    return jsonResponse({ authenticated: false, configured: false });
  }
  const authenticated = await verifySessionRequest(request, env);
  return jsonResponse({ authenticated, configured: true });
}
