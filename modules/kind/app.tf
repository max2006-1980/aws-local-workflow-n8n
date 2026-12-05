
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

resource "helm_release" "n8n" {
  name       = "n8n"
  repository = "oci://ghcr.io/n8n-io/n8n-helm-chart"
  chart      = "n8n"
  version    = "2.0.0"

  namespace        = "n8n"
  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

  depends_on = [
    helm_release.argo_events
  ]
}
