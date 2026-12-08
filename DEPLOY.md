# Fix the broken deployment

## What was wrong

`https://5k6learn-mathbot.utpalparmar78.workers.dev/` served **only `index.html`**.
Every asset the page requests was missing:

- `/css/fonts.css`, `/css/base.css`, `/css/palettes.css`, `/css/layout.css`, `/css/components.css` → **404**
- `/js/*.js` and `/fonts/*.woff2` → **404**

The page therefore rendered as raw, unstyled HTML. The source files were always
present in `frontend/` locally and on GitHub — only the deployed Worker was
missing them.

## Option A — deploy the full site (recommended)

This uploads `frontend/` in full to the existing Worker name, so the
`workers.dev` URL stays the same and **all** assets are served.

From this folder:

```powershell
npx wrangler login
npx wrangler deploy
```

`wrangler.toml` is already configured with `name = "5k6learn-mathbot"` and
`[assets] directory = "./frontend/"`. No Worker code file is needed.

Afterwards check:

```powershell
irm https://5k6learn-mathbot.utpalparmar78.workers.dev/css/base.css | Select-Object -First 3
```

You should see CSS, not a 404.

## Option B — dashboard-only fix (no CLI)

If you originally created the Worker in the Cloudflare dashboard and cannot use
Wrangler here:

1. Open the Worker **5k6learn-mathbot** in the Cloudflare dashboard → **Edit code**.
2. Replace the code with `deploy/worker-dashboard.js`.
3. Deploy.

That makes the Worker serve `index.html`, CSS, JS and fonts from the public
GitHub repository, so the existing URL renders correctly. Option A is still
preferable because it has no runtime dependency on GitHub.

## Option C — one self-contained file

`frontend/standalone.html` has all CSS, JavaScript and fonts inlined, so it
needs **no** sibling files at all. Upload that single file as `index.html`
to any static host (or use it as the HTML string in a minimal Worker). It can
be regenerated with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build-standalone.ps1
```

## Verify

Open <https://5k6learn-mathbot.utpalparmar78.workers.dev/> and confirm:

- dark editorial layout, local fonts, colour-palette button in the header;
- the tool index populates and the workbench calculates when you press Enter.

Hard-refresh (`Ctrl+F5`) once after redeploying — Cloudflare may have cached
the unstyled HTML/page.
