# Airgapped SLDS Storybook

This workspace vendors [salesforce-ux/design-system](https://github.com/salesforce-ux/design-system) under `design-system/`. The deployable surface is **static Storybook** built into `.www` and served by **nginx** in a small container.

## Prerequisites (online build machine)

- Node.js: upstream `.nvmrc` is **16**; builds were verified with newer Node using `NODE_OPTIONS=--openssl-legacy-provider` for Webpack 4.
- Docker (for the image).
- Helm 3 (for cluster install).

## Install dependencies (online)

```bash
cd design-system
export PUPPETEER_SKIP_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
npm ci
```

If `prepare` (Snyk / Husky) fails in your environment, use `npm ci --ignore-scripts` and skip git hooks in airgap.

## Build static Storybook

```bash
export NODE_OPTIONS=--openssl-legacy-provider
cd design-system
npm run build && npm run dist && npm run storybook:build
```

Or from the repo root:

```bash
chmod +x scripts/airgap-build.sh
./scripts/airgap-build.sh
```

## Local smoke test (no Docker / Helm)

After `.www` exists, verify the static site responds:

```bash
./scripts/smoke-local.sh
```

Optional: open the printed URL in a browser, or run `npx http-server design-system/.www -p 9002` and visit `http://127.0.0.1:9002`.

## Docker image

```bash
cd design-system
docker build -t your-registry.example.com/slds-storybook:v1 .
docker push your-registry.example.com/slds-storybook:v1
```

Airgap transfer: `docker save your-registry.example.com/slds-storybook:v1 | gzip > slds-storybook.tar.gz` then `docker load` on the offline side and push to your private registry.

## Helm

```bash
helm upgrade --install slds-storybook ./charts/slds-storybook \
  --set image.repository=your-registry.example.com/slds-storybook \
  --set image.tag=v1 \
  --set image.pullPolicy=IfNotPresent
```

Enable Ingress in `values.yaml` or with `--set ingress.enabled=true` and set hosts/TLS as needed.

## Local smoke test (no Kubernetes)

```bash
cd design-system
npx --yes http-server .www -p 9002
# open http://127.0.0.1:9002
```

## Dev server (optional, not for airgap K8s)

```bash
cd design-system
npm start
# http://localhost:9002
```
