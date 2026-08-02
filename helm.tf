# helm.tf

locals {
  namespaces = {
    "namespace-1" = {
      replica_count = 3
      app_version   = "latest"
    }
    "namespace-2" = {
      replica_count = 3
      app_version   = "stable"
    }
  }
}

resource "helm_release" "app_deployment" {
  for_each = local.namespaces

  name             = "my-app-${each.key}"
  chart            = "${path.module}/helm-base" # Points to your local chart directory
  namespace        = each.key
  create_namespace = true # Automatically handles namespace creation

  # Pass dynamic values into the Helm chart
  set {
    name  = "replicaCount"
    value = each.value.replica_count
  }

  set {
    name  = "image.tag"
    value = each.value.app_version
  }

  set {
    name  = "serviceAccount.create"
    value = "true"
  }
  set {
    name  = "rbac.create"
    value = "true"
  }

  # Ensure the Kind cluster is fully running before Helm tries to deploy
  depends_on = [kind_cluster.local_k8s]
}