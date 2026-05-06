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

# AMI Ubuntu 24.04 LTS (par défaut)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (éditeur officiel Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# AMI Amazon Linux 2023 (optionnel)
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
  description = "Security group pour instance EC2 ${var.instance_name}"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr
  }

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

# ─── Instance EC2 ────────────────────────────────────────────
locals {
  # Sélectionne l'AMI selon l'OS choisi
  selected_ami = var.custom_ami != "" ? var.custom_ami : (
    var.os_type == "ubuntu" ? data.aws_ami.ubuntu.id : data.aws_ami.amazon_linux.id
  )

  # Sélectionne l'utilisateur SSH selon l'OS choisi
  ssh_user = var.os_type == "ubuntu" ? "ubuntu" : "ec2-user"
}

resource "aws_instance" "main" {
  ami                    = local.selected_ami
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  root_block_device {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size
    delete_on_termination = true
    encrypted             = true

    tags = merge(var.common_tags, {
      Name = "${var.instance_name}-root-volume"
    })
  }

  user_data = var.user_data_script != "" ? var.user_data_script : <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    systemctl enable --now nginx
    echo "<h1>Hello depuis Terraform - Ubuntu !</h1>" > /var/www/html/index.html
  EOF

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [ami]
  }

  tags = merge(var.common_tags, {
    Name        = var.instance_name
    Environment = var.environment
    OS          = var.os_type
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
