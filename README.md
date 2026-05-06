# 🚀 Terraform — Déploiement EC2 sur AWS

## 📁 Structure des fichiers

```
.
├── main.tf                  # Ressources AWS (EC2, Security Group, EIP)
├── variables.tf             # Déclaration de toutes les variables
├── outputs.tf               # Informations affichées après apply
├── terraform.tfvars.example # Exemple de configuration (sans données sensibles)
├── .gitignore               # Fichiers exclus de Git
└── README.md                # Ce guide
```

> ⚠️ Le fichier `terraform.tfvars` n'est **pas inclus** dans ce dépôt car il
> contient des données sensibles (IP, nom de clé, région...).
> Créez le vôtre en vous basant sur `terraform.tfvars.example`.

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
  --key-name nom-de-votre-cle \
  --query "KeyMaterial" \
  --output text > ~/.ssh/nom-de-votre-cle.pem

# Sécuriser le fichier (obligatoire pour SSH)
chmod 400 ~/.ssh/nom-de-votre-cle.pem
```

> ⚠️ Ne jamais commiter le fichier `.pem` sur Git.

---

## ⚙️ Configuration — terraform.tfvars

Copiez le fichier exemple et remplissez vos propres valeurs :

```bash
cp terraform.tfvars.example terraform.tfvars
```

Puis éditez `terraform.tfvars` :

```hcl
aws_region    = "eu-west-3"            # Région AWS (Paris)
instance_name = "mon-serveur-web"
instance_type = "t3.micro"
environment   = "dev"

# OS : "ubuntu" (par défaut) ou "amazon-linux"
os_type = "ubuntu"

# Réseau
allowed_ssh_cidr  = ["VOTRE_IP/32"]   # Remplacer par votre IP publique
enable_http       = true
enable_https      = true
assign_elastic_ip = false

# Clé .pem créée via AWS CLI
key_name = "nom-de-votre-cle"

# Tags communs
common_tags = {
  ManagedBy   = "Terraform"
  Project     = "Mon-Projet"
  Owner       = "votre-nom"
  Environment = "dev"
}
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
ssh_command         = "ssh -i ~/.ssh/nom-de-votre-cle.pem ubuntu@35.180.101.196"
```

---

## 🔌 Se connecter à l'instance

Utilisez directement la commande affichée dans les outputs :
```bash
ssh -i ~/.ssh/nom-de-votre-cle.pem ubuntu@<instance_public_ip>
```

Ou ajoutez une entrée dans `~/.ssh/config` pour simplifier :
```
Host mon-ec2-terraform
    HostName <instance_public_ip>
    User ubuntu
    IdentityFile ~/.ssh/nom-de-votre-cle.pem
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

## 🔒 Sécurité

### Fichiers exclus de Git (.gitignore)

```gitignore
.terraform/              # Binaire provider AWS (674 MB, retéléchargeable via terraform init)
terraform.tfstate        # State (contient toutes les données de l'infra en clair)
terraform.tfstate.backup
terraform.tfvars         # Variables sensibles (IP, clés, région...)
*.tfvars
```

### Pourquoi ces fichiers sont sensibles ?

| Fichier | Risque |
|---|---|
| `terraform.tfstate` | Contient IPs, IDs, Security Groups en clair |
| `terraform.tfvars` | Contient votre IP personnelle et le nom de vos clés |
| `.terraform/` | Binaire de 674 MB inutile à versionner |
| `*.pem` | Clé privée SSH — accès direct à vos serveurs |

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
git config --local user.name  "votre-pseudo-github"
git config --local user.email "votre-email@example.com"
```
