
### ---  Application  --- ### 
resource "helm_release" "argo_events" {
  name             = "argo-events"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-events"
  namespace        = "argo-events"
  version          = "2.4.9"
  create_namespace = true

  atomic          = true
  cleanup_on_fail = true
  wait            = true
  timeout         = 900

  depends_on = [
    helm_release.ingress_nginx
  ]
}

resource "helm_release" "n8n_postgresql" {
  name       = "n8n-postgresql"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "postgresql"
  version    = "16.7.27"

  namespace        = "n8n"
  create_namespace = true

  values = [
    yamlencode({
      architecture = "standalone"

      global = {
        security = {
          allowInsecureImages = true
        }
      }

      image = {
        registry   = "docker.io"
        repository = "bitnamilegacy/postgresql"
        tag        = "17.6.0-debian-12-r4"
      }

      auth = {
        username = "n8n"
        password = var.n8n_postgres_password
        database = "n8n"
      }

      primary = {
        persistence = {
          enabled      = true
          storageClass = "standard"
          size         = "10Gi"
        }
      }
    })
  ]

  wait    = true
  timeout = 600

  depends_on = [
    helm_release.argo_events
  ]
}

resource "helm_release" "n8n" {
  name       = "n8n"
  repository = "oci://ghcr.io/n8n-io/n8n-helm-chart"
  chart      = "n8n"
  version    = "2.0.0"
  namespace  = "n8n"

  create_namespace = true

  values = [
    yamlencode({
      queueMode = {
        enabled            = true
        workerReplicaCount = 1
        workerConcurrency  = 5
      }

      redis = {
        enabled = true
        host    = "YOUR_REDIS_SERVICE"
        port    = 6379
      }

      database = {
        type     = "postgresdb"
        host     = "YOUR_POSTGRES_SERVICE"
        port     = 5432
        database = "n8n"
        schema   = "public"
        user     = "n8n"
      }

      secretRefs = {
        env = {
          N8N_ENCRYPTION_KEY      = var.n8n_encryption_key
          N8N_RUNNERS_AUTH_TOKEN = var.n8n_runner_token
        }
      }

      config = {
        timezone = "Asia/Jerusalem"
      }
    })
  ]

  wait    = true
  atomic  = true
  timeout = 600

  depends_on = [
    helm_release.argo_events,
    kubernetes_secret_v1.n8n_core_secrets
  ]
}
