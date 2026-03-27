#!/usr/bin/env bash
# Build SLDS static Storybook, Docker image, and optional Helm package.
# Run from repo root: ./scripts/airgap-build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DS="$ROOT/design-system"

export PUPPETEER_SKIP_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
# Webpack 4 on Node 17+ / OpenSSL 3
export NODE_OPTIONS="${NODE_OPTIONS:---openssl-legacy-provider}"

cd "$DS"
npm run build
npm run dist
npm run storybook:build

IMAGE_NAME="${IMAGE_NAME:-slds-storybook}"
IMAGE_TAG="${IMAGE_TAG:-$(git -C "$DS" rev-parse --short HEAD 2>/dev/null || echo local)}"

docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" .
docker tag "${IMAGE_NAME}:${IMAGE_TAG}" "${IMAGE_NAME}:latest"

echo "Built image ${IMAGE_NAME}:${IMAGE_TAG}"
echo "Helm: helm upgrade --install slds-storybook \"$ROOT/charts/slds-storybook\" --set image.repository=${IMAGE_NAME} --set image.tag=${IMAGE_TAG}"

if [[ "${HELM_PACKAGE:-0}" == "1" ]]; then
  helm package "$ROOT/charts/slds-storybook" --destination "$ROOT/dist"
  echo "Packaged chart to $ROOT/dist"
fi
