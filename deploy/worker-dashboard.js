/**
 * Quick fix for a Worker created in the Cloudflare dashboard that only served
 * index.html. Paste this into the Worker editor (workers.dev) and deploy.
 *
 * It serves every frontend file straight from the public GitHub repository,
 * so /css/*.css, /js/*.js and /fonts/*.woff2 stop returning 404.
 *
 * For a proper deployment that does not depend on GitHub at runtime, use
 * wrangler.toml with `npx wrangler deploy` instead (see DEPLOY.md).
 */

const REPO =
  "https://raw.githubusercontent.com/utpalparmar78-sud/5k6learn_mathbot/main/frontend/";

const TYPES = {
  html: "text/html; charset=utf-8",
  css: "text/css; charset=utf-8",
  js: "text/javascript; charset=utf-8",
  woff2: "font/woff2",
  json: "application/json; charset=utf-8",
  svg: "image/svg+xml",
  txt: "text/plain; charset=utf-8",
  xml: "application/xml; charset=utf-8",
};

export default {
  async fetch(request) {
    const path = decodeURIComponent(new URL(request.url).pathname);
    const rel = (path === "/" || path === "" ? "/index.html" : path)
      .replace(/^\/+/, "")
      .replace(/\.\./g, ""); // no path traversal

    const res = await fetch(REPO + rel, { cf: { cacheTtl: 3600 } });
    if (!res.ok) return new Response("Not found", { status: 404 });

    const ext = rel.split(".").pop().toLowerCase();
    return new Response(res.body, {
      headers: {
        "content-type": TYPES[ext] || "application/octet-stream",
        "cache-control": "public, max-age=3600",
      },
    });
  },
};
