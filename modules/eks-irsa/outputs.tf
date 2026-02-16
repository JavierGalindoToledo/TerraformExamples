output "role_arn" {
  description = "ARN del rol IAM asumo por el Service Account"
  value       = aws_iam_role.eks_role.arn
}

output "service_account_name" {
  description = "Nombre del Service Account de K8s creado"
  value       = kubernetes_service_account.sa.metadata[0].name
}