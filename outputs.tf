output "irsa_role_arn" {
  description = "ARN del rol IAM creado para el ServiceAccount (Escenario 1)"
  value       = module.identity.role_arn
}

output "appmesh_id" {
  description = "ID del Mesh creado (Escenario 2)"
  value       = module.networking.mesh_id
}

output "dms_task_arn" {
  description = "ARN de la tarea de replicación DMS (Escenario 3)"
  value       = module.data.replication_task_arn
}

output "athena_results_bucket" {
  description = "Bucket donde Athena guardará los resultados"
  value       = module.data.athena_bucket
}