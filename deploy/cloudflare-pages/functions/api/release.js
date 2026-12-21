import releaseMeta from "../../lib/release-meta.json";
import { jsonResponse, verifySessionRequest } from "../../lib/auth.js";

export async function onRequestGet({ request, env }) {
  const authenticated = await verifySessionRequest(request, env);
  if (!authenticated) {
    return jsonResponse({ error: "unauthorized" }, 401);
  }

  return jsonResponse({
    ...releaseMeta,
    downloadUrl: "/api/download",
  });
}
