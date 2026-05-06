# ============================================================
# variables.tf — Variables configurables
# ============================================================

variable "aws_region" {
  description = "Région AWS où déployer l'instance"
  type        = string
  default     = "eu-west-1"   # Irlande — changer selon votre région
}

variable "instance_name" {
  description = "Nom de l'instance EC2"
  type        = string
  default     = "mon-serveur-ec2"
}

variable "instance_type" {
  description = "Type d'instance EC2 (t2.micro, t3.small, t3.medium…)"
  type        = string
  default     = "t2.micro"    # Éligible au Free Tier AWS
}

variable "environment" {
  description = "Environnement (dev / staging / prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "La valeur doit être : dev, staging ou prod."
  }
}

variable "root_volume_size" {
  description = "Taille du volume racine en Go"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Type de volume EBS (gp3, gp2, io1…)"
  type        = string
  default     = "gp3"
}

variable "allowed_ssh_cidr" {
  description = "Liste des CIDR autorisés à accéder en SSH (ex: ['203.0.113.0/32'])"
  type        = list(string)
  default     = ["0.0.0.0/0"]   # ⚠️ Restreindre à votre IP en production !
}

variable "public_key_path" {
  description = "Chemin vers la clé publique SSH (laisser vide pour ne pas créer de key pair)"
  type        = string
  default     = ""
  # Exemple : "~/.ssh/id_rsa.pub"
}

variable "custom_ami" {
  description = "ID d'une AMI personnalisée (laisser vide pour utiliser Amazon Linux 2023)"
  type        = string
  default     = ""
}

variable "enable_http" {
  description = "Ouvrir le port 80 (HTTP)"
  type        = bool
  default     = false
}

variable "enable_https" {
  description = "Ouvrir le port 443 (HTTPS)"
  type        = bool
  default     = false
}

variable "assign_elastic_ip" {
  description = "Assigner une Elastic IP (IP publique fixe) à l'instance"
  type        = bool
  default     = false
}

variable "user_data_script" {
  description = "Script de démarrage personnalisé (User Data). Laisser vide pour le script par défaut."
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Tags communs appliqués à toutes les ressources"
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Project   = "EC2-Demo"
  }
}
