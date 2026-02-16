output "replication_task_arn" {
  description = "ARN de la tarea de replicación DMS"
  value       = aws_dms_replication_task.task.replication_task_arn
}

output "dms_replication_instance_arn" {
  description = "ARN de la instancia de replicación"
  value       = aws_dms_replication_instance.dms.replication_instance_arn
}

output "athena_bucket" {
  description = "Nombre del bucket de salida de Athena"
  value       = aws_s3_bucket.athena_output.bucket
}