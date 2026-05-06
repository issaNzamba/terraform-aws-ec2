# 🚀 Terraform — Déploiement EC2 sur AWS

## 📁 Structure des fichiers

```
.
├── main.tf                 # Ressources AWS (EC2, Security Group, EIP)
├── variables.tf            # Déclaration de toutes les variables
├── outputs.tf              # Informations affichées après apply
├── terraform.tfvars        # Vos valeurs personnalisées
├── .gitignore              # Fichiers exclus de Git
└── README.md               # Ce guide
```

---

## ✅ Prérequis

1. **Terraform** ≥ 1.3 installé : https://developer.hashicorp.com/terraform/install
2. **AWS CLI** configuré avec vos credentials :
   ```bash
   aws configure
   # AWS Access Key ID     : AKIA...
   # AWS Secret Access Key : xxxxxx
   # Default region name   : eu-west-3
   ```

---

## 🔑 Créer la clé SSH (.pem) via AWS CLI

```bash
# Créer la clé sur AWS et la télécharger localement
aws ec2 create-key-pair \
  --key-name ec2-dev-key \
  --query "KeyMaterial" \
  --output text > ~/.ssh/ec2-dev-key.pem

# Sécuriser le fichier (obligatoire pour SSH)
chmod 400 ~/.ssh/ec2-dev-key.pem
```

> ⚠️ Ne jamais commiter le fichier `.pem` sur Git.

---

## ⚙️ Configuration — terraform.tfvars

Adaptez les valeurs à votre projet :

```hcl
aws_region    = "eu-west-3"       # Région AWS (Paris)
instance_name = "mon-serveur-web"
instance_type = "t3.micro"
environment   = "dev"

# OS : "ubuntu" (par défaut) ou "amazon-linux"
os_type = "ubuntu"

# Réseau
allowed_ssh_cidr  = ["VOTRE_IP/32"]  # Remplacer par votre IP publique
enable_http       = true
enable_https      = true
assign_elastic_ip = false

# Clé .pem créée via AWS CLI
key_name = "ec2-dev-key"
```

### Trouver votre IP publique :
```bash
curl ifconfig.me
```

---

## 🖥️ OS supportés

| os_type | AMI | Utilisateur SSH |
|---|---|---|
| `ubuntu` (par défaut) | Ubuntu 24.04 LTS | `ubuntu` |
| `amazon-linux` | Amazon Linux 2023 | `ec2-user` |

---

## 🟢 Déployer l'instance EC2

```bash
# 1. Initialiser Terraform (télécharge le provider AWS)
terraform init

# 2. Prévisualiser les changements
terraform plan

# 3. Déployer l'infrastructure
terraform apply
# Confirmer avec : yes
```

Après le déploiement, Terraform affiche les outputs :
```
instance_id         = "i-0a26c397e2634c9ea"
instance_public_ip  = "35.180.101.196"
os_type             = "ubuntu"
ssh_command         = "ssh -i ~/.ssh/ec2-dev-key.pem ubuntu@35.180.101.196"
```

---

## 🔌 Se connecter à l'instance

Utilisez directement la commande affichée dans les outputs :
```bash
ssh -i ~/.ssh/ec2-dev-key.pem ubuntu@<instance_public_ip>
```

Ou ajoutez une entrée dans `~/.ssh/config` pour simplifier :
```
Host mon-ec2-terraform
    HostName <instance_public_ip>
    User ubuntu
    IdentityFile ~/.ssh/ec2-dev-key.pem
    IdentitiesOnly yes
    ServerAliveInterval 60
```

Puis connectez-vous simplement avec :
```bash
ssh mon-ec2-terraform
```

---

## 🔴 Supprimer l'instance EC2

```bash
terraform destroy
# Confirmer avec : yes
```

> ⚠️ Cette commande supprime toutes les ressources créées : instance, Security Group et EIP.

---

## 🔧 Cas d'usage courants

### Changer le type d'instance
```hcl
instance_type = "t3.medium"
```
Puis : `terraform apply`

### Passer à Amazon Linux
```hcl
os_type = "amazon-linux"
```

### Activer une IP publique fixe
```hcl
assign_elastic_ip = true
```

### Déployer dans une autre région
```hcl
aws_region = "eu-west-1"   # Irlande
```

---

## 🔒 Sécurité — .gitignore

Les fichiers suivants sont exclus de Git :

```gitignore
.terraform/             # Binaire provider AWS (674 MB, retéléchargeable)
terraform.tfstate       # State (contient données sensibles en clair)
terraform.tfstate.backup
*.tfvars                # Variables (contiennent IPs et secrets)
```

> ⚠️ Ne jamais commiter `terraform.tfstate` — il contient toutes les informations
> de votre infrastructure en clair (IPs, IDs, Security Groups...).

---

## 📌 Commandes utiles

```bash
terraform fmt          # Formater les fichiers .tf
terraform validate     # Vérifier la syntaxe
terraform show         # Afficher l'état actuel
terraform output       # Réafficher les outputs
terraform state list   # Lister les ressources gérées
```

---

## 🗂️ Configuration Git par projet

Si vous utilisez plusieurs comptes GitHub, configurez l'identité localement :

```bash
git config --local user.name  "issaNzamba"
git config --local user.email "votre-email@example.com"
```
