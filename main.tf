# Create the local Kubernetes cluster inside Docker
resource "kind_cluster" "local_k8s" {
  name           = "local-dev-cluster"
  node_image     = "kindest/node:v1.31.0" # You can adjust the K8s version here
  wait_for_ready = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    # Control Plane Node
    node {
      role = "control-plane"

      # Optional: Map ports from your machine to the cluster 
      # Useful if you plan to use an Ingress Controller later
      extra_port_mappings {
        container_port = 80
        host_port      = 80
        protocol       = "TCP"
      }
      extra_port_mappings {
        container_port = 443
        host_port      = 443
        protocol       = "TCP"
      }
    }

    # Worker Node
    node {
      role = "worker"
    }
  }
}

# (Optional) Verify connectivity by deploying a sample namespace
resource "kubernetes_namespace" "dev" {
  metadata {
    name = "development"
  }

  # Ensure the namespace is only built AFTER the cluster is fully ready
  depends_on = [kind_cluster.local_k8s]
}

# Output the kubeconfig content so you can use it with kubectl
output "kubeconfig" {
  value     = kind_cluster.local_k8s.kubeconfig
  sensitive = true
}

# Create a directory to store the certificates locally
resource "local_file" "cluster_ca" {
  filename = "${path.module}/certs/ca.crt"
  content  = kind_cluster.local_k8s.cluster_ca_certificate
}

resource "local_file" "client_cert" {
  filename = "${path.module}/certs/client.crt"
  content  = kind_cluster.local_k8s.client_certificate
}

resource "local_file" "client_key" {
  filename = "${path.module}/certs/client.key"
  content  = kind_cluster.local_k8s.client_key
}