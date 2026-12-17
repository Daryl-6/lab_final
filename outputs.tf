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
