
module "eks-irsa" {
  source           = "./modules/identity"
  eks_cluster_name = var.eks_cluster_name
  bucket_name      = "mi-app-bucket-${var.environment}"
}

module "app-mesh-mtls" {
  source              = "./modules/networking"
  acm_certificate_arn = var.acm_certificate_arn
  service_name        = "api-customer"
}

module "dms-athena" {
  source             = "./modules/data"
  environment        = var.environment
  dms_instance_class = var.dms_instance_class
}