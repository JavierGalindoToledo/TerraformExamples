resource "aws_appmesh_mesh" "main" {
  name = "global-mesh"
  spec {
    egress_filter {
      type = "ALLOW_ALL"
    }
  }
}

resource "aws_appmesh_virtual_node" "api customer" {
  name      = "${var.service_name}-vn"
  mesh_name = aws_appmesh_mesh.main.name

  spec {
    service_discovery {
      dns {
        hostname = "${var.service_name}.default.svc.cluster.local"
      }
    }

    # Listener
    listener {
      port_mapping {
        port     = 8080
        protocol = "http"
      }

      tls {
        # Forzar mTLS
        mode = "STRICT"
        
        certificate {
          acm {
            certificate_arn = var.acm_certificate_arn
          }
        }
      }
    }

    # backend defaults
    backend_defaults {
      client_policy {
        tls {
          enforce = true
          validation {
            trust {
              acm {
                certificate_authority_arns = [var.acm_certificate_arn]
              }
            }
          }
        }
      }
    }
  }

  # EXPLICACIÓN DE SEGURIDAD:
  # 1. Listener "STRICT": Obliga a que el tráfico entrante esté cifrado.
  # 2. Backend Defaults "Enforce": Obliga a que este nodo cifre todo lo que envía.
  # 3. Validation (Backend): Usa la CA de ACM para verificar que el destino es confiable.
}