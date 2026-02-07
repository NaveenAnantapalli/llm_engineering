#!/usr/bin/env bash
set -euo pipefail

RELEASE_NAME="${1:-valkey}"
NAMESPACE="${2:-valkey}"
VALUES_FILE="values.yaml"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Building Helm dependencies..."
helm dependency build "$SCRIPT_DIR"

echo "==> Deploying Valkey Cluster (${RELEASE_NAME}) to namespace: ${NAMESPACE}"
helm upgrade --install "$RELEASE_NAME" "$SCRIPT_DIR" \
  --namespace "$NAMESPACE" \
  --create-namespace \
  --values "$SCRIPT_DIR/$VALUES_FILE" \
  --wait \
  --timeout 10m

echo "==> Deployment complete."
echo ""
echo "Cluster topology: 3 leaders + 3 replicas (1 replica per leader)"
echo ""
echo "To check cluster status:"
echo "  kubectl -n ${NAMESPACE} exec -it ${RELEASE_NAME}-valkey-cluster-0 -- valkey-cli cluster info"
echo ""
echo "To list cluster nodes:"
echo "  kubectl -n ${NAMESPACE} exec -it ${RELEASE_NAME}-valkey-cluster-0 -- valkey-cli cluster nodes"
echo ""
echo "To get the password (if auto-generated):"
echo "  kubectl -n ${NAMESPACE} get secret ${RELEASE_NAME}-valkey-cluster -o jsonpath='{.data.valkey-password}' | base64 -d"
