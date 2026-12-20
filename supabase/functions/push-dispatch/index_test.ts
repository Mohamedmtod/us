// Lightweight Deno verification for push-dispatch Edge Function (run via `deno test`).
// Checks static security/privacy invariants without requiring Firebase secrets.
import { assert, assertStringIncludes } from "jsr:@std/assert@1";

const source = await Deno.readTextFile(new URL("./index.ts", import.meta.url));

Deno.test("handles CORS preflight OPTIONS requests", () => {
  assertStringIncludes(source, "Access-Control-Allow-Origin");
  assertStringIncludes(source, "OPTIONS");
});

Deno.test("keeps push copy lock-screen safe (no private note text leak)", () => {
  assertStringIncludes(source, "warmFirstPersonCopy");
  assert(
    !source.includes("latest_note_text"),
    "Edge Function must never read or leak raw note text onto lock screens",
  );
});

Deno.test("checks notification preferences and device tokens before sending", () => {
  assertStringIncludes(source, "notification_preferences");
  assertStringIncludes(source, "device_tokens");
});
