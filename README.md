# Basic Argo CD Namespace Test

This is a minimal project for testing how Argo CD manages a namespace and its namespaced Kubernetes resources.

## Managed Resources

- `internal-gateway` Namespace
- `gateway-ops-sa` ServiceAccount
- `gateway-resource-reader` Role
- `gateway-resource-reader-binding` RoleBinding

No cert-manager, CSI driver, Gateway API, ConfigMap, or other infrastructure is required.

## Prerequisites

- Docker
- Kind
- kubectl
- A GitHub repository for this project

## 1. Create the Kind Cluster

```bash
kind create cluster --config kind/kind-config.yaml
kubectl cluster-info --context kind-cloudops-gitops
```

## 2. Install Argo CD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
```

Get the initial password:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

Open the UI:

```bash
kubectl port-forward svc/argocd-server -n argocd 8081:443
```

Log in at `https://localhost:8081` with username `admin`.

## 3. Configure and Push Git

Set the repository URLs in:

- `bootstrap/root-app.yaml`
- `infrastructure/platform-config-app.yaml`

Then push:

```bash
git add .
git commit -m "Add basic Argo CD namespace test"
git branch -M main
git remote add origin https://github.com/Yogesh9287187/Argo-cd-with-kind-02.git
git push -u origin main
```

## 4. Bootstrap Argo CD

```bash
kubectl apply -f bootstrap/root-app.yaml
```

The root Application creates only the `platform-config` Application.

## Verify

```bash
kubectl get applications -n argocd
kubectl get namespace internal-gateway
kubectl get serviceaccount,role,rolebinding -n internal-gateway
```

## Test Self-Healing

Delete a managed resource and watch Argo CD recreate it:

```bash
kubectl delete serviceaccount gateway-ops-sa -n internal-gateway
kubectl get serviceaccount gateway-ops-sa -n internal-gateway -w
```

Stop watching with `Ctrl+C`.

Delete and recreate the namespace to test the complete resource lifecycle:

```bash
kubectl delete namespace internal-gateway
kubectl get namespace internal-gateway -w
```

Argo CD should recreate the namespace and then recreate all resources inside it.

## Repository Structure

```text
kind/kind-config.yaml
bootstrap/root-app.yaml
infrastructure/platform-config-app.yaml
platform-config/base/
  kustomization.yaml
  00-namespaces.yaml
  02-namespaced-rbac.yaml
```

## Cleanup

```bash
kind delete cluster --name cloudops-gitops
```
