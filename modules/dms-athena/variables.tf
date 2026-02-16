variable "environment" { type = string }
variable "dms_instance_class" { type = string }

# --- VARIABLES NUEVAS PARA SECRETOS ---
variable "db_username" {
  description = "Usuario de base de datos"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Contraseña de base de datos"
  type        = string
  sensitive   = true
}