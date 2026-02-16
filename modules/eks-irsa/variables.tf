variable "eks_cluster_name" { type = string }
variable "bucket_name" { type = string }
variable "namespace" {
  type    = string
  default = "default"
}
variable "service_account_name" {
  type    = string
  default = "sa-microservice"
}