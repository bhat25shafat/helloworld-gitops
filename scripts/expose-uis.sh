#!/usr/bin/env bash
set -euo pipefail

CTX="${1:-kind-gitops-lab}"
ARGO_LOCAL_PORT="${ARGO_LOCAL_PORT:-28080}"
DASHBOARD_LOCAL_PORT="${DASHBOARD_LOCAL_PORT:-28443}"

check_port_free() {
  local port="$1"
  if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    echo "Port $port is already in use. Set a different port and retry." >&2
    echo "Example: ARGO_LOCAL_PORT=29080 DASHBOARD_LOCAL_PORT=29443 ./scripts/expose-uis.sh" >&2
    exit 1
  fi
}

cleanup() {
  if [[ -n "${ARGO_PID:-}" ]]; then kill "$ARGO_PID" 2>/dev/null || true; fi
  if [[ -n "${K8S_PID:-}" ]]; then kill "$K8S_PID" 2>/dev/null || true; fi
}
trap cleanup EXIT INT TERM

check_port_free "$ARGO_LOCAL_PORT"
check_port_free "$DASHBOARD_LOCAL_PORT"

echo "Using context: $CTX"

echo "Starting Argo CD UI on https://localhost:${ARGO_LOCAL_PORT} ..."
kubectl --context "$CTX" port-forward -n argocd svc/argocd-server "${ARGO_LOCAL_PORT}:443" >/tmp/argocd-pf.log 2>&1 &
ARGO_PID=$!

echo "Starting Kubernetes Dashboard UI on https://localhost:${DASHBOARD_LOCAL_PORT} ..."
kubectl --context "$CTX" port-forward -n kubernetes-dashboard svc/kubernetes-dashboard "${DASHBOARD_LOCAL_PORT}:443" >/tmp/k8s-dashboard-pf.log 2>&1 &
K8S_PID=$!

sleep 2

echo
echo "Argo CD URL: https://localhost:${ARGO_LOCAL_PORT}"
echo "Argo CD user: admin"
echo "Argo CD password command:"
echo "kubectl -n argocd get secret argocd-initial-admin-secret --context $CTX -o jsonpath='{.data.password}' | base64 -d; echo"
echo
echo "Kubernetes Dashboard URL: https://localhost:${DASHBOARD_LOCAL_PORT}"
echo "Kubernetes Dashboard token command:"
echo "kubectl create token admin-user -n kubernetes-dashboard --context $CTX"
echo
echo "Press Ctrl+C to stop both port-forwards."

wait
