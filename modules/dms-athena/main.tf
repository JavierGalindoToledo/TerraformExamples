resource "aws_s3_bucket" "datalake" {
  bucket = "datalake-raw-${var.environment}"
}

resource "aws_iam_role" "dms_role" {
  name = "dms-s3-role-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "dms.amazonaws.com" } }]
  })
}

# instancias de DMS
resource "aws_dms_replication_instance" "dms" {
  replication_instance_id    = "dms-${var.environment}"
  replication_instance_class = var.dms_instance_class
  allocated_storage          = 50
}

# Credenciales como variables de entorno
resource "aws_secretsmanager_secret_version" "db_creds_val" {
  secret_id     = aws_secretsmanager_secret.db_creds.id
  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
  })
}

resource "aws_secretsmanager_secret" "db_creds" {
  name        = "dms-aurora-creds-${var.environment}"
  description = "Credenciales para acceso DMS a Aurora"
}

# Política para permitir a DMS leer el secreto
resource "aws_iam_policy" "dms_secrets_policy" {
  name        = "dms-secrets-access-${var.environment}"
  description = "Permite a DMS leer credenciales de Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = [aws_secretsmanager_secret.db_creds.arn]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_secrets" {
  role       = aws_iam_role.dms_role.name
  policy_arn = aws_iam_policy.dms_secrets_policy.arn
}

resource "aws_dms_endpoint" "source" {
  endpoint_id   = "source-aurora"
  endpoint_type = "source"
  engine_name   = "aurora-postgresql"
  
  secrets_manager_arn             = aws_secretsmanager_secret.db_creds.arn
  secrets_manager_access_role_arn = aws_iam_role.dms_role.arn
  
  server_name   = "aurora-cluster-endpoint"
  port          = 5432
  database_name = "production_db"
}


resource "aws_dms_s3_endpoint" "target" {
  endpoint_id             = "target-s3"
  endpoint_type           = "target"
  
  bucket_name             = aws_s3_bucket.datalake.id
  service_access_role_arn = aws_iam_role.dms_role.arn
  
  date_partition_enabled   = true
  date_partition_sequence  = "YYYYMMDD"
  date_partition_delimiter = "SLASH"
  data_format              = "parquet"
}

# Table mappings
resource "aws_dms_replication_task" "task" {
  replication_task_id      = "replication-task-${var.environment}"
  migration_type           = "full-load-and-cdc"
  replication_instance_arn = aws_dms_replication_instance.dms.replication_instance_arn
  source_endpoint_arn      = aws_dms_endpoint.source.endpoint_arn
  target_endpoint_arn      = aws_dms_endpoint.target.endpoint_arn


  table_mappings = jsonencode({
    rules = [
      {
        "rule-type" = "selection",
        "rule-id"   = "1",
        "rule-name" = "include-trx-tables",
        "object-locator" = {
          "schema-name" = "public",
          "table-name"  = "trx_%"
        },
        "rule-action" = "include"
      }
    ]
  })
}

resource "aws_s3_bucket" "athena_output" {
  bucket = "athena-results-${var.environment}"
}

resource "aws_athena_workgroup" "analytics" {
  name = "analytics-wg"
  configuration {
    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_output.bucket}/output/"
    }
  }
}