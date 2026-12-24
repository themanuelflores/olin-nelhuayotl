resource "kubernetes_namespace_v1" "external_secrets" {
  count = var.enable_external_secrets ? 1 : 0

  metadata {
    name = var.eso_namespace
    labels = {
      "app.kubernetes.io/part-of" = "olin-nelhuayotl"
    }
  }
}

resource "helm_release" "external_secrets" {
  count = var.enable_external_secrets ? 1 : 0

  name       = "external-secrets"
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = var.eso_chart_version
  namespace  = kubernetes_namespace_v1.external_secrets[0].metadata[0].name

  values = [
    yamlencode({
      installCRDs = true
    })
  ]
}

resource "kubernetes_secret_v1" "onepassword_connect_token" {
  count = var.enable_cluster_secret_store ? 1 : 0

  metadata {
    name      = "onepassword-connect-token"
    namespace = var.eso_namespace
  }

  data = {
    token = var.onepassword_connect_token
  }

  type = "Opaque"
}

resource "kubernetes_manifest" "onepassword_cluster_secret_store" {
  count = var.enable_cluster_secret_store ? 1 : 0

  depends_on = [
    helm_release.external_secrets,
    kubernetes_secret_v1.onepassword_connect_token,
  ]

  manifest = {
    apiVersion = "external-secrets.io/v1beta1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "onepassword-connect"
    }
    spec = {
      provider = {
        onepassword = merge(
          {
            connectHost = var.onepassword_connect_host
            auth = {
              secretRef = {
                connectTokenSecretRef = {
                  name      = kubernetes_secret_v1.onepassword_connect_token[0].metadata[0].name
                  namespace = var.eso_namespace
                  key       = "token"
                }
              }
            }
          },
          length(var.onepassword_vaults) > 0 ? { vaults = var.onepassword_vaults } : {}
        )
      }
    }
  }
}

resource "helm_release" "nvidia_device_plugin" {
  count = var.enable_nvidia_device_plugin ? 1 : 0

  name             = "nvidia-device-plugin"
  repository       = "https://nvidia.github.io/k8s-device-plugin"
  chart            = "nvidia-device-plugin"
  version          = var.nvidia_device_plugin_version
  namespace        = "kube-system"
  create_namespace = false

  # Tolerate preemptible compute nodes (e.g. Olin Tlanextli gaming workstation)
  # and optionally pin to GPU-equipped nodes / containerd nvidia RuntimeClass.
  values = [
    yamlencode(merge(
      {
        tolerations = [
          {
            key      = "olin.network/preemptible"
            operator = "Equal"
            value    = "true"
            effect   = "PreferNoSchedule"
          }
        ]
      },
      var.nvidia_runtime_class_name != "" ? { runtimeClassName = var.nvidia_runtime_class_name } : {},
      length(var.nvidia_node_selector) > 0 ? { nodeSelector = var.nvidia_node_selector } : {},
      var.nvidia_time_slicing_replicas > 1 ? {
        config = {
          default = "default"
          map = {
            default = yamlencode({
              version = "v1"
              flags = {
                migStrategy = "none"
              }
              sharing = {
                timeSlicing = {
                  renameByDefault            = false
                  failRequestsGreaterThanOne = false
                  resources = [
                    {
                      name     = "nvidia.com/gpu"
                      replicas = var.nvidia_time_slicing_replicas
                    }
                  ]
                }
              }
            })
          }
        }
      } : {}
    ))
  ]
}
