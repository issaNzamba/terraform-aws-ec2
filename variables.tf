# ============================================================
# variables.tf — Variables configurables
# ============================================================

variable "aws_region" {
  description = "Région AWS où déployer l instance"
  type        = string
  default     = "eu-west-3"
}

variable "instance_name" {
  description = "Nom de l instance EC2"
  type        = string
  default     = "mon-serveur-ec2"
}

variable "instance_type" {
  description = "Type d instance EC2"
  type        = string
  default     = "t3.micro"
}

variable "os_type" {
  description = "Système d exploitation : ubuntu (par défaut) ou amazon-linux"
  type        = string
  default     = "ubuntu"

  validation {
    condition     = contains(["ubuntu", "amazon-linux"], var.os_type)
    error_message = "La valeur doit être : ubuntu ou amazon-linux."
  }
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
  description = "Type de volume EBS (gp3, gp2, io1...)"
  type        = string
  default     = "gp3"
}

variable "allowed_ssh_cidr" {
  description = "Liste des CIDR autorisés en SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "key_name" {
  description = "Nom de la Key Pair .pem créée via AWS CLI"
  type        = string
  default     = ""
}

variable "custom_ami" {
  description = "ID d une AMI personnalisée (laisser vide pour utiliser os_type)"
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
  description = "Assigner une Elastic IP à l instance"
  type        = bool
  default     = false
}

variable "user_data_script" {
  description = "Script de démarrage personnalisé"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Tags communs à toutes les ressources"
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Project   = "EC2-Demo"
  }
}
