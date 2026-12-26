resource "kubernetes_namespace" "openbao" {
  metadata {
    name = "openbao"
  }
}

resource "random_bytes" "openbao_unseal" {
  length = 32
}

resource "kubernetes_secret" "openbao_unseal" {
  metadata {
    name = "openbao-unseal"
    namespace = kubernetes_namespace.openbao.metadata[0].name
  }

  data = {
    key = random_bytes.openbao_unseal.base64
  }

  type = "Opaque"
}