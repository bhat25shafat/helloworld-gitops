# Local GitOps UI + Workflow Labs

## Prerequisites
- kind cluster: `kind-gitops-lab`
- Argo CD installed
- ApplicationSet deployed from this repo

## 1. Expose UIs
Run from `gitops-repo`:

```bash
./scripts/expose-uis.sh
```

Open:
- Argo CD UI: `https://localhost:28080`
- Kubernetes Dashboard: `https://localhost:28443`

## 2. Login Details
### Argo CD login
User:
```text
admin
```

Password:
```bash
kubectl -n argocd get secret argocd-initial-admin-secret --context kind-gitops-lab -o jsonpath='{.data.password}' | base64 -d; echo
```

### Kubernetes Dashboard token
```bash
kubectl create token admin-user -n kubernetes-dashboard --context kind-gitops-lab
```

## 3. Lab A - Observe GitOps State
1. In Argo UI, open `helloworld-dev` and `helloworld-staging`.
2. Confirm both show `Synced` and `Healthy`.
3. In Kubernetes Dashboard, inspect:
   - Namespace `dev`: deployment `helloworld-dev`
   - Namespace `staging`: deployment `helloworld-staging`

CLI cross-check:
```bash
kubectl get applications -n argocd --context kind-gitops-lab
kubectl get deploy,po,svc -n dev --context kind-gitops-lab
kubectl get deploy,po,svc -n staging --context kind-gitops-lab
```

## 4. Lab B - Self-Heal Demo
Force drift manually:
```bash
kubectl scale deployment helloworld-dev -n dev --replicas=0 --context kind-gitops-lab
```

Watch recovery:
```bash
kubectl get deploy -n dev --context kind-gitops-lab -w
```

Expected: Argo CD auto-sync/self-heal restores replicas to desired state.

## 5. Lab C - Change Desired State via Git
Update staging replicas in `appsets/helloworld-appset.yaml` from `2` to `3`, then:

```bash
git add appsets/helloworld-appset.yaml
git commit -m "Scale staging to 3 replicas"
git push
```

Observe in Argo UI and verify:
```bash
kubectl get deploy helloworld-staging -n staging --context kind-gitops-lab
```

## 6. Lab D - Release New App Version
In `app-repo`:
```bash
docker build -t helloworld:0.1.1 .
kind load docker-image helloworld:0.1.1 --name gitops-lab
```

In `gitops-repo/appsets/helloworld-appset.yaml`, change `imageTag` for `dev` or `staging` to `0.1.1`, commit and push.

Validate version rollout:
```bash
kubectl get pods -n dev --context kind-gitops-lab
kubectl describe deploy helloworld-dev -n dev --context kind-gitops-lab | rg Image
```

## 7. Lab E - Manual Sync Mode (Optional)
Disable auto-sync temporarily:
```bash
kubectl patch application helloworld-dev -n argocd --context kind-gitops-lab --type merge -p '{"spec":{"syncPolicy":null}}'
```

Make a Git change and push. In Argo UI, press `Sync` manually.

Re-enable auto-sync:
```bash
kubectl patch application helloworld-dev -n argocd --context kind-gitops-lab --type merge -p '{"spec":{"syncPolicy":{"automated":{"prune":true,"selfHeal":true},"syncOptions":["CreateNamespace=true"]}}}'
```
