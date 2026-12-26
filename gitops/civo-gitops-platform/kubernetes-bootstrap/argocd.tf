resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = "argocd"
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "7.7.10" # Pin chart versions for reproducible builds
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name

  set {
    name  = "config.params.server\\.insecure"
    value = true
  }

  set {
    name  = "controller.resources.requests.cpu"
    value = "100m"
  }

  set {
    name  = "controller.resources.requests.memory"
    value = "256Mi"
  }

  depends_on = [kubernetes_namespace_v1.argocd]
}