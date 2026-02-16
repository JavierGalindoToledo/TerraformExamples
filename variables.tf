variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "eks_cluster_name" {
  description = "Nombre del clúster EKS existente"
  type        = string
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El entorno debe ser 'dev', 'staging' o 'prod'."
  }
}

variable "dms_instance_class" {
  description = "Tipo de instancia para replicación DMS"
  type        = string
  default     = "dms.t3.medium"
  validation {
    condition     = can(regex("^dms\\.", var.dms_instance_class))
    error_message = "La clase de instancia DMS debe comenzar con 'dms.' (ej. dms.t3.medium)."
  }
}

variable "acm_certificate_arn" {
  description = "ARN del certificado ACM para App Mesh"
  type        = string
  validation {
    condition     = can(regex("^arn:aws:acm:", var.acm_certificate_arn))
    error_message = "Debe proporcionar un ARN válido de AWS ACM."
  }
}
