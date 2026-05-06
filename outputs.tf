# ============================================================
# outputs.tf — Informations affichées après le déploiement
# ============================================================

output "instance_id" {
  description = "ID de l instance EC2"
  value       = aws_instance.main.id
}

output "instance_public_ip" {
  description = "Adresse IP publique de l instance"
  value       = var.assign_elastic_ip ? aws_eip.ec2_eip[0].public_ip : aws_instance.main.public_ip
}

output "instance_private_ip" {
  description = "Adresse IP privee de l instance"
  value       = aws_instance.main.private_ip
}

output "instance_public_dns" {
  description = "Nom DNS public de l instance"
  value       = aws_instance.main.public_dns
}

output "instance_state" {
  description = "Etat de l instance"
  value       = aws_instance.main.instance_state
}

output "ami_used" {
  description = "AMI utilisee"
  value       = aws_instance.main.ami
}

output "os_type" {
  description = "Systeme exploitation utilise"
  value       = var.os_type
}

output "ssh_command" {
  description = "Commande SSH pour se connecter a l instance"
  value       = var.key_name != "" ? "ssh -i ~/.ssh/${var.key_name}.pem ${local.ssh_user}@${var.assign_elastic_ip ? aws_eip.ec2_eip[0].public_ip : aws_instance.main.public_ip}" : "Aucune cle SSH configuree"
}

output "security_group_id" {
  description = "ID du Security Group"
  value       = aws_security_group.ec2_sg.id
}
