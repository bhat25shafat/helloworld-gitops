# Local GitOps Execution Runbook (Mac + kind + Argo CD)

This runbook captures the exact practical flow we executed to get a fully local GitOps lab working.

## 1. Repositories
We split into two repos:
- App repo: `https://github.com/bhat25shafat/helloworld-app`
- GitOps repo: `https://github.com/bhat25shafat/helloworld-gitops`

Local paths:
- `/Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/app-repo`
- `/Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/gitops-repo`

## 2. Cluster and Argo CD
Kind cluster used:
- Name: `gitops-lab`
- Context: `kind-gitops-lab`

Quick verification:
```bash
kind get clusters
kubectl cluster-info --context kind-gitops-lab
kubectl get nodes --context kind-gitops-lab -o wide
kubectl get pods -n argocd --context kind-gitops-lab
```

## 3. Build and load local app image
From app repo:
```bash
cd /Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/app-repo
docker build -t helloworld:0.1.0 .
kind load docker-image helloworld:0.1.0 --name gitops-lab
```

## 4. Deploy with Argo CD ApplicationSet
From GitOps repo:
```bash
cd /Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/gitops-repo
kubectl apply --context kind-gitops-lab -f appsets/helloworld-appset.yaml
kubectl get applicationsets -n argocd --context kind-gitops-lab
kubectl get applications -n argocd --context kind-gitops-lab
```

Expected generated apps:
- `helloworld-dev`
- `helloworld-staging`

## 5. Verify deployment
```bash
kubectl get deploy,po,svc -n dev --context kind-gitops-lab
kubectl get deploy,po,svc -n staging --context kind-gitops-lab
kubectl get applications -n argocd --context kind-gitops-lab
```

## 6. Functional test
```bash
kubectl --context kind-gitops-lab port-forward -n dev svc/helloworld-dev 8081:80
# new terminal
curl http://127.0.0.1:8081/
```

Expected:
```text
Hello World from GitOps! env=dev
```

For staging:
```bash
kubectl --context kind-gitops-lab port-forward -n staging svc/helloworld-staging 8082:80
curl http://127.0.0.1:8082/
```

## 7. Argo CD UI and Kubernetes Dashboard
Default local UI ports (chosen to avoid Jenkins 8080 conflict):
- Argo CD: `28080`
- Kubernetes Dashboard: `28443`

Use helper script:
```bash
cd /Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/gitops-repo
./scripts/expose-uis.sh
```

If ports conflict:
```bash
ARGO_LOCAL_PORT=29080 DASHBOARD_LOCAL_PORT=29443 ./scripts/expose-uis.sh
```

### Argo CD login
- Username: `admin`
- Password:
```bash
kubectl -n argocd get secret argocd-initial-admin-secret --context kind-gitops-lab -o jsonpath='{.data.password}' | base64 -d; echo
```

### Kubernetes Dashboard login
Token:
```bash
kubectl create token admin-user -n kubernetes-dashboard --context kind-gitops-lab
```

## 8. Background port-forward option
If you prefer detached mode in your own shell:
```bash
nohup kubectl --context kind-gitops-lab port-forward -n argocd svc/argocd-server 28080:443 >/tmp/argocd-ui.log 2>&1 &
nohup kubectl --context kind-gitops-lab port-forward -n kubernetes-dashboard svc/kubernetes-dashboard 28443:443 >/tmp/k8s-ui.log 2>&1 &
```

Verify:
```bash
lsof -nP -iTCP:28080 -sTCP:LISTEN
lsof -nP -iTCP:28443 -sTCP:LISTEN
curl -k -I https://127.0.0.1:28080
curl -k -I https://127.0.0.1:28443
```

Stop:
```bash
pkill -f 'port-forward -n argocd svc/argocd-server 28080:443'
pkill -f 'port-forward -n kubernetes-dashboard svc/kubernetes-dashboard 28443:443'
```

## 9. Known pitfalls we hit (and fix)
1. `localhost:8080` conflict with Jenkins.
- Fix: moved Argo UI to `28080`.

2. Port-forward appears to work but curl fails later.
- Cause: port-forward process exited.
- Fix: keep process in a dedicated terminal or run detached with `nohup`.

3. `connection refused` on UI ports.
- Fix: verify listeners with `lsof` and restart forwards.

## 10. Day-2 quick checks
```bash
kubectl get pods -A --context kind-gitops-lab
kubectl get svc -A --context kind-gitops-lab
kubectl get applications -n argocd --context kind-gitops-lab
kubectl get applicationsets -n argocd --context kind-gitops-lab
```
