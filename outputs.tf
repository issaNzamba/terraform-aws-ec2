# ============================================================
# outputs.tf — Informations affichées après le déploiement
# ============================================================

output "instance_id" {
  description = "ID de l'instance EC2"
  value       = aws_instance.main.id
}

output "instance_public_ip" {
  description = "Adresse IP publique de l'instance"
  value       = var.assign_elastic_ip ? aws_eip.ec2_eip[0].public_ip : aws_instance.main.public_ip
}

output "instance_private_ip" {
  description = "Adresse IP privée de l'instance"
  value       = aws_instance.main.private_ip
}

output "instance_public_dns" {
  description = "Nom DNS public de l'instance"
  value       = aws_instance.main.public_dns
}

output "instance_state" {
  description = "État de l'instance (running, stopped…)"
  value       = aws_instance.main.instance_state
}

output "ami_used" {
  description = "AMI utilisée pour l'instance"
  value       = aws_instance.main.ami
}

output "ssh_command" {
  description = "Commande SSH pour se connecter à l'instance"
  value       = var.public_key_path != "" ? "ssh -i ~/.ssh/id_rsa ec2-user@${var.assign_elastic_ip ? aws_eip.ec2_eip[0].public_ip : aws_instance.main.public_ip}" : "Aucune clé SSH configurée"
}

output "security_group_id" {
  description = "ID du Security Group"
  value       = aws_security_group.ec2_sg.id
}
