variable "aws_region" {
  description = "Région AWS de déploiement"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Préfixe de nommage des ressources de la Phase 1"
  type        = string
  default     = "admissions-p1"
}

variable "vpc_cidr" {
  description = "Bloc CIDR du VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Bloc CIDR du sous-réseau public"
  type        = string
  default     = "10.10.1.0/24"
}

variable "instance_type" {
  description = "Type d'instance EC2 pour le POC"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Nom de la paire de clés SSH EC2"
  type        = string
  default     = "vockey"
}

variable "app_port" {
  description = "Port d'écoute de l'application web"
  type        = number
  default     = 80
}
