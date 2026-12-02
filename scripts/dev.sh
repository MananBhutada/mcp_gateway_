#!/usr/bin/env bash
# Local k3d bring-up: builds images, imports them, installs the chart.
set -euo pipefail
cd "$(dirname "$0")/.."
k3d cluster list gateway >/dev/null 2>&1 || k3d cluster create gateway -p "80:80@loadbalancer"
for s in gateway woo-mcp weather-mcp currency-mcp; do docker build -t gateway/$s:latest services/$s; done
docker build -t gateway/dashboard:latest dashboard
k3d image import -c gateway gateway/gateway:latest gateway/woo-mcp:latest gateway/weather-mcp:latest gateway/currency-mcp:latest gateway/dashboard:latest
helm upgrade --install mcp-gateway infrastructure/helm/mcp-gateway -f infrastructure/helm/mcp-gateway/values-local.yaml --set secrets.anthropicApiKey="${ANTHROPIC_API_KEY:-}"
echo "Add to /etc/hosts:  127.0.0.1 store.gateway.local dashboard.gateway.local"
echo "Dashboard: http://dashboard.gateway.local  (admin key = secrets.bootstrapAdminKey)"
