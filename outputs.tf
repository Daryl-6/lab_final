output "vpc_id" {
  description = "ID du VPC créé"
  value       = aws_vpc.poc.id
}

output "public_subnet_id" {
  description = "ID du sous-réseau public"
  value       = aws_subnet.public.id
}

output "instance_id" {
  description = "ID de l'instance EC2 Ubuntu"
  value       = aws_instance.ubuntu_poc.id
}

output "public_ip" {
  description = "Adresse IP publique de l'instance Ubuntu"
  value       = aws_instance.ubuntu_poc.public_ip
}

output "app_url" {
  description = "URL d'accès à l'application web"
  value       = "http://${aws_instance.ubuntu_poc.public_ip}:${var.app_port}"
}
output "rds_endpoint" {
  description = "Endpoint de la base RDS MySQL"
  value       = aws_db_instance.students_db.address
}

output "p2_public_ip" {
  description = "Adresse IP publique de la VM Phase 2"
  value       = aws_instance.ubuntu_p2.public_ip
}

output "p2_app_url" {
  description = "URL de l'application Phase 2"
  value       = "http://${aws_instance.ubuntu_p2.public_ip}:${var.app_port}/students"
}
output "p3_alb_dns_name" {
  description = "DNS public de l'Application Load Balancer"
  value       = aws_lb.admissions_alb.dns_name
}

output "p3_app_url" {
  description = "URL d'accès à l'application via l'ALB"
  value       = "http://${aws_lb.admissions_alb.dns_name}/students"
}