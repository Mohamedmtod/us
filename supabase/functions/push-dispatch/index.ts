import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type EventType = "note" | "interaction" | "status";
type AvatarType = "boy" | "girl";

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function base64UrlEncode(data: Uint8Array | string): string {
  const bytes =
    typeof data === "string" ? new TextEncoder().encode(data) : data;
  let binary = "";
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function pemToArrayBuffer(pem: string): ArrayBuffer {
  const normalized = pem
    .replace(/\\n/g, "\n")
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");
  const binary = atob(normalized);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

function parseServiceAccount(raw: string): ServiceAccount {
  let candidate = raw.trim();
  if (
    (candidate.startsWith("'") && candidate.endsWith("'")) ||
    (candidate.startsWith('"') && candidate.endsWith('"'))
  ) {
    try {
      const unwrapped = JSON.parse(candidate);
      if (typeof unwrapped === "string") {
        candidate = unwrapped.trim();
      } else if (unwrapped && typeof unwrapped === "object") {
        return unwrapped as ServiceAccount;
      }
    } catch {
      candidate = candidate.slice(1, -1).trim();
    }
  }
  if (candidate.startsWith('{\\"') || candidate.startsWith("{\\n")) {
    candidate = candidate
      .replace(/\\"/g, '"')
      .replace(/\\\\n/g, "\\n");
  }
  return JSON.parse(candidate) as ServiceAccount;
}

async function getFcmAccessToken(sa: ServiceAccount): Promise<string> {
  const nowSec = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const payload = base64UrlEncode(
    JSON.stringify({
      iss: sa.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: nowSec,
      exp: nowSec + 3600,
    }),
  );

  const signingInput = `${header}.${payload}`;
  const cryptoKey = await crypto.subtle.importKey(
    "pkcs8",
    pemToArrayBuffer(sa.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    cryptoKey,
    new TextEncoder().encode(signingInput),
  );
  const assertion = `${signingInput}.${base64UrlEncode(new Uint8Array(signature))}`;

  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  if (!tokenRes.ok) {
    const errText = await tokenRes.text();
    throw new Error(`OAuth token exchange failed (${tokenRes.status}): ${errText}`);
  }
  const tokenJson = (await tokenRes.json()) as { access_token?: string };
  if (!tokenJson.access_token) {
    throw new Error("Missing access_token from Google OAuth response");
  }
  return tokenJson.access_token;
}

function warmFirstPersonCopy(params: {
  eventType: EventType;
  senderName: string;
  senderAvatar: AvatarType;
  subtype?: string;
}): {
  title: string;
  body: string;
} {
  const { eventType, senderName, senderAvatar, subtype } = params;
  const cleanName = senderName.trim();
  const title = cleanName.length > 0 ? `${cleanName} 🤍` : "بينّا 🤍";
  const fromBoy = senderAvatar !== "girl";

  // Lock-screen safe copy: warm first-person Mohamed<->Tasbeeh voice without
  // leaking private note text onto a locked screen.
  switch (eventType) {
    case "note":
      return {
        title,
        body: fromBoy
          ? "سيبتلك كلمة حلوة.. افتحي شوفيها 💌"
          : "سيبتلك كلمة حلوة.. افتح شوفها 💌",
      };
    case "interaction":
      switch (subtype) {
        case "hug":
          return {
            title,
            body: fromBoy
              ? "عايز حضن منك دلوقتي 🫂🤍"
              : "عايزة حضن منك دلوقتي 🫂🤍",
          };
        case "kiss":
          return {
            title,
            body: fromBoy
              ? "بعتلك بوسة حلوة 💋🤍"
              : "بعتلك بوسة 💋🤍",
          };
        case "cheer_up":
          return {
            title,
            body: fromBoy
              ? "ماتفكريش في حاجة.. أنا جنبك وهنعدّيها سوا ✨🤍"
              : "متضايقش نفسك.. أنا جنبك ✨🤍",
          };
        case "im_here":
          return {
            title,
            body: fromBoy
              ? "أنا هنا جنبك ومش رايح في حتة 🤍"
              : "أنا هنا جنبك يا حبيبي 🤍",
          };
        case "thinking_of_you":
          return {
            title,
            body: fromBoy
              ? "افتكرتك دلوقتي ووحشتيني 💭🤍"
              : "افتكرتك دلوقتي ووحشتني 💭🤍",
          };
        case "good_night":
          return {
            title,
            body: fromBoy
              ? "تصبحي على خير يا جميلة 🌙🤍"
              : "تصبح على خير يا حبيبي 🌙🤍",
          };
        case "accepted":
          return {
            title,
            body: fromBoy
              ? "قبلت طلبك بحب 🤍🫂"
              : "قبلت طلبك بحب 🤍🫂",
          };
        case "rejected":
        case "declined":
          return {
            title,
            body: fromBoy
              ? "مشغول ثواني دلوقتي بس هرجعلك 🤍"
              : "مشغولة ثواني دلوقتي بس هرجعلك 🤍",
          };
        default:
          return {
            title,
            body: fromBoy
              ? "بعتلك إحساس دافي مني ليكي 🤍"
              : "بعتلك إحساس دافي مني ليك 🤍",
          };
      }
    case "status":
      return {
        title,
        body: fromBoy
          ? "غيّرت حالتي دلوقتي.. تعالي شوفي بعمل إيه ✨"
          : "غيّرت حالتي دلوقتي.. تعال شوف بعمل إيه ✨",
      };
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      return jsonResponse({ error: "Missing Supabase env configuration" }, 500);
    }

    const authHeader = req.headers.get("Authorization") ?? "";
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
      error: authError,
    } = await userClient.auth.getUser();
    if (authError || !user) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const body = (await req.json().catch(() => ({}))) as {
      event_type?: string;
      subtype?: string;
      interaction_id?: string;
      interaction_type?: string;
      variant?: string;
      status?: string;
    };
    const eventType = body.event_type;
    const subtype = typeof body.subtype === "string" ? body.subtype.trim() : undefined;
    const interactionId =
      typeof body.interaction_id === "string" ? body.interaction_id.trim() : "";
    const interactionType =
      typeof body.interaction_type === "string" ? body.interaction_type.trim() : "";
    const variant =
      typeof body.variant === "string" ? body.variant.trim() : "";
    const interactionStatus =
      typeof body.status === "string" ? body.status.trim() : "";
    if (
      eventType !== "note" &&
      eventType !== "interaction" &&
      eventType !== "status"
    ) {
      return jsonResponse(
        { error: "event_type must be note, interaction, or status" },
        400,
      );
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const { data: couple, error: coupleErr } = await adminClient
      .from("couples")
      .select("id, member_one, member_two")
      .or(`member_one.eq.${user.id},member_two.eq.${user.id}`)
      .not("member_two", "is", null)
      .limit(1)
      .maybeSingle();

    if (coupleErr) {
      return jsonResponse({ error: coupleErr.message }, 500);
    }
    if (!couple || !couple.member_two) {
      return jsonResponse({ dispatched: false, reason: "not_paired" });
    }

    const partnerId =
      couple.member_one === user.id ? couple.member_two : couple.member_one;

    // Selective notification preferences are independent from Availability.
    const { data: prefs } = await adminClient
      .from("notification_preferences")
      .select(
        "notes_enabled, interactions_enabled, status_notifications_enabled",
      )
      .eq("user_id", partnerId)
      .maybeSingle();

    const notesEnabled = prefs?.notes_enabled ?? true;
    const interactionsEnabled = prefs?.interactions_enabled ?? true;
    const statusEnabled = prefs?.status_notifications_enabled ?? false;

    const allowed =
      (eventType === "note" && notesEnabled) ||
      (eventType === "interaction" && interactionsEnabled) ||
      (eventType === "status" && statusEnabled);

    if (!allowed) {
      return jsonResponse({
        dispatched: false,
        reason: "preference_disabled",
        event_type: eventType,
      });
    }

    // ADR-ENV-03: remote push targets Android FCM tokens only (iOS uses In-App/Local).
    const { data: tokens, error: tokensErr } = await adminClient
      .from("device_tokens")
      .select("id, token")
      .eq("user_id", partnerId)
      .eq("platform", "android");

    if (tokensErr) {
      return jsonResponse({ error: tokensErr.message }, 500);
    }
    if (!tokens || tokens.length === 0) {
      return jsonResponse({
        dispatched: false,
        reason: "no_android_tokens",
      });
    }

    const rawSa = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
    if (!rawSa) {
      return jsonResponse({
        dispatched: false,
        reason: "firebase_secret_missing",
      });
    }

    let sa: ServiceAccount;
    try {
      sa = parseServiceAccount(rawSa);
    } catch (parseErr) {
      const t = rawSa.trim();
      return jsonResponse({
        dispatched: false,
        reason: "firebase_secret_invalid_format",
        parse_hint: `len=${t.length},c0=${t.charCodeAt(0) || 0},c1=${t.charCodeAt(1) || 0}`,
        error: parseErr instanceof Error ? parseErr.message : String(parseErr),
      });
    }
    const accessToken = await getFcmAccessToken(sa);
    const { data: senderProfile } = await adminClient
      .from("profiles")
      .select("display_name, avatar_type")
      .eq("id", user.id)
      .maybeSingle();

    const senderName = (senderProfile?.display_name as string | undefined) ?? "";
    const senderAvatar: AvatarType =
      senderProfile?.avatar_type === "girl" ? "girl" : "boy";
    const copy = warmFirstPersonCopy({
      eventType,
      senderName,
      senderAvatar,
      subtype,
    });

    let sentCount = 0;
    let failedCount = 0;
    const staleTokenIds: string[] = [];

    for (const row of tokens) {
      const fcmRes = await fetch(
        `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token: row.token,
              notification: {
                title: copy.title,
                body: copy.body,
              },
              data: {
                event_type: eventType,
                subtype: subtype ?? "",
                interaction_id: interactionId,
                interaction_type: interactionType,
                variant,
                status: interactionStatus,
                sender_name: senderName,
                sender_avatar: senderAvatar,
                couple_id: couple.id,
                route: "/home",
              },
              android: {
                priority: "high",
                notification: {
                  channel_id: "between_us_channel",
                  visibility: "PRIVATE",
                },
              },
            },
          }),
        },
      );

      if (fcmRes.ok) {
        sentCount++;
      } else {
        failedCount++;
        const errPayload = await fcmRes.text();
        if (
          fcmRes.status === 404 ||
          errPayload.includes("UNREGISTERED")
        ) {
          staleTokenIds.push(row.id);
        }
      }
    }

    if (staleTokenIds.length > 0) {
      await adminClient.from("device_tokens").delete().in("id", staleTokenIds);
    }

    return jsonResponse({
      dispatched: sentCount > 0,
      sent_count: sentCount,
      failed_count: failedCount,
      cleaned_stale: staleTokenIds.length,
    });
  } catch (error) {
    return jsonResponse(
      { error: error instanceof Error ? error.message : String(error) },
      500,
    );
  }
});
