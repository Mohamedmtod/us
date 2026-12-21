import { jsonResponse, verifySessionRequest } from "../../lib/auth.js";

const OBJECT_KEY = "downloads/between-us.apk";
const APK_CONTENT_TYPE = "application/vnd.android.package-archive";
const APK_DISPOSITION = 'attachment; filename="between-us.apk"';

function unauthorizedResponse(request) {
  const accept = request.headers.get("Accept") || "";
  if (accept.includes("text/html")) {
    return new Response(null, {
      status: 302,
      headers: {
        Location: "/?auth=required",
        "Cache-Control": "no-store",
      },
    });
  }
  return jsonResponse({ error: "unauthorized" }, 401);
}

function baseApkHeaders(etag) {
  const headers = new Headers();
  headers.set("Content-Type", APK_CONTENT_TYPE);
  headers.set("Content-Disposition", APK_DISPOSITION);
  headers.set("Cache-Control", "no-cache, no-store, must-revalidate");
  headers.set("Accept-Ranges", "bytes");
  if (etag) {
    headers.set("ETag", etag);
  }
  return headers;
}

export async function onRequestHead({ request, env }) {
  const authenticated = await verifySessionRequest(request, env);
  if (!authenticated) {
    return unauthorizedResponse(request);
  }

  if (!env.APK_BUCKET) {
    return jsonResponse({ error: "storage_unavailable" }, 503);
  }

  const obj = await env.APK_BUCKET.head(OBJECT_KEY);
  if (!obj) {
    return jsonResponse({ error: "not_found" }, 404);
  }

  const headers = baseApkHeaders(obj.httpEtag);
  headers.set("Content-Length", String(obj.size));
  return new Response(null, { status: 200, headers });
}

export async function onRequestGet({ request, env }) {
  const authenticated = await verifySessionRequest(request, env);
  if (!authenticated) {
    return unauthorizedResponse(request);
  }

  if (!env.APK_BUCKET) {
    return jsonResponse({ error: "storage_unavailable" }, 503);
  }

  const rangeHeader = request.headers.get("Range");
  if (!rangeHeader) {
    const obj = await env.APK_BUCKET.get(OBJECT_KEY);
    if (!obj) {
      return jsonResponse({ error: "not_found" }, 404);
    }
    const headers = baseApkHeaders(obj.httpEtag);
    headers.set("Content-Length", String(obj.size));
    return new Response(obj.body, { status: 200, headers });
  }

  const obj = await env.APK_BUCKET.get(OBJECT_KEY, { range: request.headers });
  if (!obj) {
    return jsonResponse({ error: "not_found" }, 404);
  }

  const size = obj.size;
  const r = obj.range;
  let start = 0;
  let end = size - 1;

  if (r && typeof r === "object") {
    if (typeof r.suffix === "number") {
      start = Math.max(0, size - r.suffix);
      end = size - 1;
    } else if (typeof r.offset === "number") {
      start = Math.max(0, Math.min(r.offset, size - 1));
      if (typeof r.length === "number") {
        end = Math.min(start + r.length - 1, size - 1);
      } else {
        end = size - 1;
      }
    }
  }

  if (start > end || size === 0) {
    return new Response(null, {
      status: 416,
      headers: {
        "Content-Range": `bytes */${size}`,
        "Cache-Control": "no-store",
      },
    });
  }

  const headers = baseApkHeaders(obj.httpEtag);
  headers.set("Content-Range", `bytes ${start}-${end}/${size}`);
  headers.set("Content-Length", String(end - start + 1));
  return new Response(obj.body, { status: 206, headers });
}
