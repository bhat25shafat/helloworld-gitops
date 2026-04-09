#!/usr/bin/env bash
set -euo pipefail

CTX="${1:-kind-gitops-lab}"

cleanup() {
  if [[ -n "${ARGO_PID:-}" ]]; then kill "$ARGO_PID" 2>/dev/null || true; fi
  if [[ -n "${K8S_PID:-}" ]]; then kill "$K8S_PID" 2>/dev/null || true; fi
}
trap cleanup EXIT INT TERM

echo "Using context: $CTX"

echo "Starting Argo CD UI on https://localhost:8080 ..."
kubectl --context "$CTX" port-forward -n argocd svc/argocd-server 8080:443 >/tmp/argocd-pf.log 2>&1 &
ARGO_PID=$!

echo "Starting Kubernetes Dashboard UI on https://localhost:8443 ..."
kubectl --context "$CTX" port-forward -n kubernetes-dashboard svc/kubernetes-dashboard 8443:443 >/tmp/k8s-dashboard-pf.log 2>&1 &
K8S_PID=$!

sleep 2

echo
echo "Argo CD URL: https://localhost:8080"
echo "Argo CD user: admin"
echo "Argo CD password command:"
echo "kubectl -n argocd get secret argocd-initial-admin-secret --context $CTX -o jsonpath='{.data.password}' | base64 -d; echo"
echo
echo "Kubernetes Dashboard URL: https://localhost:8443"
echo "Kubernetes Dashboard token command:"
echo "kubectl create token admin-user -n kubernetes-dashboard --context $CTX"
echo
echo "Press Ctrl+C to stop both port-forwards."

wait
