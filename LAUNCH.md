# Launching kelam.sh

Everything in this repo is built and wired. What's left are the steps only you can do —
they involve **accounts, money, and secrets**, which is why they're not automated here.
Once these are done, the whole thing runs through GitHub CI/CD.

## The pipeline (already built)

```
Porkbun (registrar) ──nameservers──> Cloudflare (DNS + Pages)
                                          │
  push to main ─> .github/workflows/deploy-site.yml ─> Cloudflare Pages ─> https://kelam.sh
  push tag v*  ─> (kelam repo) release.yml ─────────> PyPI ─> pip install kelam
```

- `site/` — the one-page site (docs + installer + Claude skills). `functions/_middleware.js`
  makes `curl -fsSL https://kelam.sh | sh` return the installer to command-line clients and
  the page to browsers.
- `install.sh` — PyPI-only installer (uv → pipx → pip). **One** release mechanism.
- The CLI itself is published from the **`kelam` repo** (`release.yml`, trusted publishing).

## One-time human steps

### 1. Register the domain (Porkbun, costs money)
Buy **kelam.sh** at porkbun.com. Then in the domain's control panel, enable **API access**
and create an **API key + secret key**.

### 2. Cloudflare account + token
Create a Cloudflare account. Grab your **Account ID** (dashboard right sidebar) and create an
**API token** with permissions: `Account › Cloudflare Pages › Edit`, `Zone › Zone › Edit`,
`Zone › DNS › Edit`.

### 3. Create the Pages project
```bash
npm i -g wrangler
CLOUDFLARE_API_TOKEN=… CLOUDFLARE_ACCOUNT_ID=… \
  wrangler pages project create kelam-site --production-branch main
```

### 4. Wire the domain (Porkbun → Cloudflare → Pages)
```bash
export CLOUDFLARE_API_TOKEN=…  CLOUDFLARE_ACCOUNT_ID=…
export PORKBUN_API_KEY=…       PORKBUN_SECRET_KEY=…
./scripts/setup-domain.sh           # creates the CF zone, sets Porkbun NS, attaches kelam.sh
```
Nameserver propagation can take a few hours; Cloudflare then issues the TLS cert automatically.

### 5. Add GitHub secrets (this repo)
`Settings → Secrets and variables → Actions`:
- `CLOUDFLARE_API_TOKEN`
- `CLOUDFLARE_ACCOUNT_ID`

Now any push to `main` that touches `site/**` deploys the page. Trigger the first one with the
**Actions → deploy-site → Run workflow** button.

### 6. Publish the CLI to PyPI (in the `kelam` repo)
This is the single release path. One-time:
- Create a PyPI account (+ 2FA).
- Add **Trusted Publishers** for both projects `kelam-core` and `kelam`, each pointing at:
  owner `samsadsam`, repo `kelam`, workflow `release.yml`, environment `pypi`.
- In the `kelam` repo, create a GitHub **Environment** named `pypi`.

Then release any time with:
```bash
git tag v0.1.0 && git push origin v0.1.0      # in the kelam repo
```
`release.yml` builds and publishes `kelam-core` + `kelam` to PyPI via OIDC — no tokens.

## After launch

- `curl -fsSL https://kelam.sh | sh` installs the CLI.
- `https://kelam.sh` shows the docs + Claude plugin instructions.
- Updating the site = edit `site/`, push to `main`. Releasing the CLI = push a `v*` tag.
