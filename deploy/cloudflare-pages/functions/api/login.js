import {
  buildSessionCookie,
  createSessionToken,
  jsonResponse,
  timingSafeEqualPassword,
} from "../../lib/auth.js";

export async function onRequestPost({ request, env }) {
  const expected = env && typeof env.PORTAL_PASSWORD === "string" ? env.PORTAL_PASSWORD : "";
  if (!expected) {
    return jsonResponse({ ok: false, error: "not_configured" }, 503);
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ ok: false, error: "invalid_password" }, 401);
  }

  const input = body && typeof body.password === "string" ? body.password : "";
  if (!input) {
    return jsonResponse({ ok: false, error: "invalid_password" }, 401);
  }

  const match = await timingSafeEqualPassword(input, expected);
  if (!match) {
    return jsonResponse({ ok: false, error: "invalid_password" }, 401);
  }

  const token = await createSessionToken(expected);
  return jsonResponse({ ok: true }, 200, {
    "Set-Cookie": buildSessionCookie(token),
  });
}
