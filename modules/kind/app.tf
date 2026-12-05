
### --- Argo Events --- ###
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


### --- n8n Redis --- ###
resource "helm_release" "n8n_redis" {
  name       = "n8n-redis"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "redis"
  version    = "21.2.13"

  namespace        = "n8n"
  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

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
        repository = "bitnamilegacy/redis"
        tag        = "8.0.2-debian-12-r0"
      }

      auth = {
        enabled  = true
        password = var.n8n_redis_password
      }

      master = {
        persistence = {
          enabled      = true
          storageClass = "standard"
          size         = "10Gi"
        }

        resources = {
          requests = {
            cpu    = "100m"
            memory = "128Mi"
          }
          limits = {
            cpu    = "500m"
            memory = "512Mi"
          }
        }
      }

      replica = {
        replicaCount = 0
      }
    })
  ]

  depends_on = [
    helm_release.argo_events
  ]
}


### --- n8n PostgreSQL --- ###
resource "helm_release" "n8n_postgresql" {
  name       = "n8n-postgresql"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "postgresql"
  version    = "16.7.27"

  namespace        = "n8n"
  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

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

  depends_on = [
    helm_release.argo_events
  ]
}


### --- n8n Application --- ###
resource "helm_release" "n8n" {
  name       = "n8n"
  repository = "oci://ghcr.io/n8n-io/n8n-helm-chart"
  chart      = "n8n"
  version    = "2.0.0"
  namespace  = "n8n"

  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

  values = [
    yamlencode({

      queueMode = {
        enabled            = true
        workerReplicaCount = 1
        workerConcurrency  = 5
      }


      redis = {
       enabled = true
       host    = "n8n-redis-master.n8n.svc.cluster.local"
       port    = 6379

       passwordSecret = {
       name = "n8n-redis"
       key  = "redis-password"
        }
      }

      database = {
        type     = "postgresdb"
        host     = "n8n-postgresql.n8n.svc.cluster.local"
        port     = 5432
        database = "n8n"
        schema   = "public"
        user     = "n8n"

        passwordSecret = {
          name = "n8n-db-password"
          key  = "password"
        }
      }

      secretRefs = {
        existingSecret = "n8n-core-secrets"
      }

      config = {
        timezone = "Asia/Jerusalem"
      }
    })
  ]

  depends_on = [
    helm_release.argo_events,
    helm_release.n8n_postgresql,
    kubernetes_secret_v1.n8n_db_password,
    kubernetes_secret_v1.n8n_core_secrets
  ]
}
