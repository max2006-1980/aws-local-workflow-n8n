
resource "kubernetes_secret_v1" "n8n_db_password" {
  metadata {
    name      = "n8n-db-password"
    namespace = "n8n"
  }

  type = "Opaque"
  data = {
    password = var.n8n_postgres_password
  }

  depends_on = [
    helm_release.n8n_postgresql
  ]
}

resource "kubernetes_secret_v1" "n8n_core_secrets" {
  metadata {
    name      = "n8n-core-secrets"
    namespace = "n8n"
  }

  type = "Opaque"
  data = {
    N8N_ENCRYPTION_KEY     = var.n8n_encryption_key
    N8N_RUNNERS_AUTH_TOKEN = var.n8n_runner_token
  }

  depends_on = [
    helm_release.n8n_postgresql
  ]
}
