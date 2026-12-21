import { buildClearCookie, jsonResponse } from "../../lib/auth.js";

export async function onRequestPost() {
  return jsonResponse({ ok: true }, 200, {
    "Set-Cookie": buildClearCookie(),
  });
}
