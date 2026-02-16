# TerraformExamples
# Prueba Técnica Cloud Engineer - Infraestructura

Este repositorio contiene la definición de infraestructura como código (IaC) utilizando Terraform para los escenarios solicitados.

## Escenarios Cubiertos
1. **EKS + IRSA:** Implementación de seguridad de identidad "keyless" mapeando roles de IAM a ServiceAccounts de K8s.
2. **App Mesh (mTLS):** Definición de nodo virtual con encriptación estricta usando certificados ACM.
3. **DMS + Athena:** Pipeline de datos transaccionales (`trx_*`) hacia S3 con particionamiento automático.

## Decisiones Arquitectónicas
- **Seguridad (IRSA):** Se evita el uso de IAM Users estáticos. Se utiliza `sts:AssumeRoleWithWebIdentity` para que los pods obtengan credenciales temporales.
- **Validación:** Se implementaron bloques `validation {}` en `variables.tf` para prevenir errores de configuración antes del `apply` (ej. tipo de instancia DMS).
- **Optimización de Costos:** En el escenario de DMS, se habilitó `date_partition_enabled` en el endpoint de S3. Esto crea una estructura de carpetas `YYYY/MM/DD`, permitiendo que Athena escanee solo las particiones necesarias en lugar de todo el bucket.

## Manejo del Estado (State Management)
Para un equipo distribuido, el archivo `terraform.tfstate` nunca debe residir en la máquina local.

**Estrategia Propuesta:**
1. **Backend Remoto (S3):** Almacenar el estado en un bucket S3 encriptado y con versionado habilitado.
2. **Bloqueo de Estado (DynamoDB):** Utilizar una tabla de DynamoDB para gestionar el `state locking`. Esto previene que dos ingenieros ejecuten `terraform apply` simultáneamente, evitando corrupción de datos.

**Configuración sugerida:**
```hcl
terraform {
  backend "s3" {
    bucket         = "mi-empresa-terraform-state"
    key            = "network/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}