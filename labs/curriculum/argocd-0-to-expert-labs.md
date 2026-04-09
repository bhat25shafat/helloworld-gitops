# Argo CD Labs: Zero to Expert (Local kind)

This path is designed as progressive levels. Finish in order.

## Level 0 - Foundations (Absolute beginner)
Goal: Understand GitOps loop and Argo primitives.

1. Concepts to learn:
- Desired state vs live state
- Reconciliation loop
- `Application` vs `ApplicationSet`
- `Sync`, `Health`, `OutOfSync`, `Degraded`

2. Hands-on:
- Open Argo CD UI and inspect `helloworld-dev` and `helloworld-staging`.
- Use CLI:
```bash
kubectl get applications -n argocd --context kind-gitops-lab
argocd app list
```

Success criteria:
- You can explain why Git is the source of truth.

## Level 1 - First GitOps change
Goal: Make a Git change and watch auto deploy.

1. Edit `appsets/helloworld-appset.yaml` and set staging replicas from `2` to `3`.
2. Commit and push.
3. Watch in UI and CLI.

```bash
git add appsets/helloworld-appset.yaml
git commit -m "Lab: scale staging to 3"
git push
kubectl get deploy helloworld-staging -n staging --context kind-gitops-lab -w
```

Success criteria:
- Argo shows sync triggered by Git change.

## Level 2 - Drift and self-heal
Goal: Prove reconciliation and drift correction.

1. Manually drift cluster:
```bash
kubectl scale deployment helloworld-dev -n dev --replicas=0 --context kind-gitops-lab
```
2. Observe Argo self-heal restore desired replicas.

Success criteria:
- Deployment returns to desired state without manual patching.

## Level 3 - Release workflow
Goal: Roll out new image version with GitOps.

1. Build new image in app repo:
```bash
cd /Users/shafat.bhat/Library/CloudStorage/OneDrive-EmiratesGroup/Documents/gitops/app-repo
docker build -t helloworld:0.1.1 .
kind load docker-image helloworld:0.1.1 --name gitops-lab
```
2. Update `imageTag` for dev in ApplicationSet.
3. Commit and push.

Success criteria:
- Only dev moves to `0.1.1`, staging stays on old tag.

## Level 4 - Promotion pattern (dev -> staging)
Goal: Use controlled environment promotion.

1. Validate dev after update.
2. Update staging tag to match validated dev tag.
3. Commit with release note message.

Success criteria:
- Promotion is Git-driven and auditable.

## Level 5 - Operations and debugging
Goal: Operate Argo under failure conditions.

Practice:
1. Break chart values intentionally and push.
2. Investigate:
```bash
argocd app get helloworld-dev
argocd app manifests helloworld-dev
kubectl logs deploy/argocd-application-controller -n argocd --context kind-gitops-lab
```
3. Fix in Git and confirm recovery.

Success criteria:
- You can triage sync failures quickly.

## Level 6 - Advanced ApplicationSet usage
Goal: Scale app definitions safely.

Tasks:
1. Add a new env (e.g. `qa`) to list generator.
2. Override namespace, replicas, and env value.
3. Push and verify generated app.

Success criteria:
- New environment is created from a single source template.

## Level 7 - Governance and safety
Goal: Production-like controls.

Tasks:
1. Create Argo CD `Project` and restrict:
- allowed repo URL
- allowed destination namespaces
- allowed resource kinds
2. Attach apps to project.

Success criteria:
- App deploys only within allowed policy boundaries.

## Level 8 - Progressive delivery (Expert)
Goal: Introduce controlled rollout strategy.

Tasks:
1. Install Argo Rollouts.
2. Replace Deployment with Rollout (canary).
3. Observe steps in UI and verify traffic behavior.

Success criteria:
- Canary progression and rollback behavior understood.

## Recommended weekly practice plan
1. Week 1: Levels 0-2
2. Week 2: Levels 3-4
3. Week 3: Levels 5-6
4. Week 4: Levels 7-8

## Validation checklist (expert readiness)
- You can explain every Argo sync option in your manifests.
- You can recover from bad Helm values in under 10 minutes.
- You can promote version across environments with Git commits only.
- You can detect and fix drift confidently.
