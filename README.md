# Local Kubernetes GitOps with Kind and Argo CD

This repository provisions a local Kind cluster and uses Argo CD App-of-Apps and Sync Waves to install and configure the platform.

## Components

- Kind local Kubernetes cluster
- Argo CD
- cert-manager
- Secrets Store CSI Driver
- Envoy Gateway and Gateway API
- Namespaces and Kubernetes RBAC
- ConfigMap configuration
- Cert-manager self-signed certificate
- Internal HTTPS Gateway

## Prerequisites

- Docker
- Kind
- kubectl
- Argo CD CLI (optional)
- A Git remote for this repository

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

Retrieve the initial admin password:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

Port-forward the Argo CD UI:

```bash
kubectl port-forward svc/argocd-server -n argocd 8081:443
```

Open `https://localhost:8081` and log in as `admin`.

## 3. Configure the Git Remote

Replace `YOUR_USERNAME` in both repository URL fields:

- `bootstrap/root-app.yaml`
- `infrastructure/platform-config-app.yaml`

The URLs must point to this repository and its `main` branch.

```bash
git add .
git commit -m "Configure Kind and Argo CD GitOps"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/Argo-cd-with-kind.git
git push -u origin main
```

If an origin already exists, update it instead:

```bash
git remote set-url origin https://github.com/YOUR_USERNAME/Argo-cd-with-kind.git
git push -u origin main
```

## 4. Bootstrap GitOps

Apply only the root application:

```bash
kubectl apply -f bootstrap/root-app.yaml
```

Argo CD will install the infrastructure Applications first, then reconcile the platform configuration in Sync Wave order.

## Repository Structure

```text
kind/
  kind-config.yaml
bootstrap/
  root-app.yaml
infrastructure/
  cert-manager.yaml
  csi-driver.yaml
  envoy-gateway.yaml
  platform-config-app.yaml
platform-config/base/
  kustomization.yaml
  00-namespaces.yaml
  01-cluster-rbac.yaml
  02-namespaced-rbac.yaml
  03-configmaps.yaml
  04-tls-certs.yaml
  05-internal-gateway.yaml
```

## Verify the Deployment

```bash
kubectl get applications -n argocd
kubectl get secret internal-gateway-tls -n internal-gateway
kubectl get gateway -n internal-gateway
```

Test Argo CD self-healing:

```bash
kubectl delete configmap gateway-routing-config -n internal-gateway
kubectl get configmap gateway-routing-config -n internal-gateway -w
```

## Cleanup

```bash
kind delete cluster --name cloudops-gitops
```
