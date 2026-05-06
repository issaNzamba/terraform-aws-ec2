# ============================================================
# main.tf — Déploiement / Suppression d'une instance EC2 AWS
# ============================================================

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ─── Provider ────────────────────────────────────────────────
provider "aws" {
  region = var.aws_region
}

# ─── Data Sources ────────────────────────────────────────────

# Récupère l'AMI Amazon Linux 2023 la plus récente automatiquement
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ─── Security Group ──────────────────────────────────────────
resource "aws_security_group" "ec2_sg" {
  name        = "${var.instance_name}-sg"
  description = "Security group pour l'instance EC2 ${var.instance_name}"

  # SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr
  }

  # HTTP (optionnel)
  dynamic "ingress" {
    for_each = var.enable_http ? [1] : []
    content {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  # HTTPS (optionnel)
  dynamic "ingress" {
    for_each = var.enable_https ? [1] : []
    content {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    description = "Tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.instance_name}-sg"
  })
}

# ─── Key Pair (optionnel) ────────────────────────────────────
resource "aws_key_pair" "ec2_key" {
  count      = var.public_key_path != "" ? 1 : 0
  key_name   = "${var.instance_name}-key"
  public_key = file(var.public_key_path)

  tags = merge(var.common_tags, {
    Name = "${var.instance_name}-key"
  })
}

# ─── Instance EC2 ────────────────────────────────────────────
resource "aws_instance" "main" {
  ami                    = var.custom_ami != "" ? var.custom_ami : data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.public_key_path != "" ? aws_key_pair.ec2_key[0].key_name : null
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  # Stockage racine
  root_block_device {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size
    delete_on_termination = true
    encrypted             = true

    tags = merge(var.common_tags, {
      Name = "${var.instance_name}-root-volume"
    })
  }

  # Script de démarrage (User Data)
  user_data = var.user_data_script != "" ? var.user_data_script : <<-EOF
    #!/bin/bash
    dnf update -y
    echo "Instance ${var.instance_name} démarrée avec succès !" > /tmp/startup.log
  EOF

  # Empêche la destruction accidentelle en production
  lifecycle {
    prevent_destroy = false   # Mettre à true en production !
    ignore_changes  = [ami]   # Ignore les mises à jour d'AMI automatiques
  }

  tags = merge(var.common_tags, {
    Name        = var.instance_name
    Environment = var.environment
  })
}

# ─── Elastic IP (optionnel) ───────────────────────────────────
resource "aws_eip" "ec2_eip" {
  count    = var.assign_elastic_ip ? 1 : 0
  instance = aws_instance.main.id
  domain   = "vpc"

  tags = merge(var.common_tags, {
    Name = "${var.instance_name}-eip"
  })
}
