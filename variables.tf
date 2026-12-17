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
variable "private_subnet_a_cidr" {
  description = "Bloc CIDR du premier sous-réseau privé RDS"
  type        = string
  default     = "10.10.2.0/24"
}

variable "private_subnet_b_cidr" {
  description = "Bloc CIDR du second sous-réseau privé RDS"
  type        = string
  default     = "10.10.3.0/24"
}

variable "db_instance_class" {
  description = "Classe d'instance RDS MySQL"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Taille disque RDS en Go"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Nom de la base de données MySQL"
  type        = string
  default     = "STUDENTS"
}

variable "db_username" {
  description = "Utilisateur maître RDS"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Mot de passe maître RDS"
}

variable "asg_min_size" {
  description = "Nombre minimum d'instances dans l'Auto Scaling Group"
  type        = number
  default     = 1
}

variable "asg_desired_capacity" {
  description = "Nombre souhaité d'instances dans l'Auto Scaling Group"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Nombre maximum d'instances dans l'Auto Scaling Group"
  type        = number
  default     = 4
}