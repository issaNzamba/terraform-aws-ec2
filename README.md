# 🚀 Terraform — Déploiement EC2 sur AWS

## 📁 Structure des fichiers

```
.
├── main.tf            # Ressources AWS (EC2, SG, EIP, Key Pair)
├── variables.tf       # Déclaration de toutes les variables
├── outputs.tf         # Informations affichées après apply
├── terraform.tfvars   # Vos valeurs personnalisées
└── README.md          # Ce guide
```

---

## ✅ Prérequis

1. **Terraform** ≥ 1.3 installé : https://developer.hashicorp.com/terraform/install
2. **AWS CLI** configuré avec vos credentials :
   ```bash
   aws configure
   # AWS Access Key ID     : AKIA...
   # AWS Secret Access Key : xxxxxx
   # Default region name   : eu-west-1
   ```
3. Une **paire de clés SSH** (optionnel, pour accéder à l'instance) :
   ```bash
   ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
   ```

---

## 🟢 Déployer l'instance EC2

```bash
# 1. Initialiser Terraform (télécharge les providers)
terraform init

# 2. Prévisualiser les changements (aucune action réelle)
terraform plan

# 3. Déployer l'infrastructure
terraform apply

# Confirmer avec : yes
```

Après le déploiement, Terraform affiche les outputs :
```
instance_id         = "i-0abc123def456"
instance_public_ip  = "54.12.34.56"
ssh_command         = "ssh -i ~/.ssh/id_rsa ec2-user@54.12.34.56"
```

---

## 🔴 Supprimer l'instance EC2

```bash
# Détruire TOUTES les ressources créées par ce projet
terraform destroy

# Confirmer avec : yes
```

> ⚠️ Cette commande supprime l'instance, le Security Group, la Key Pair et l'EIP.

---

## 🔧 Cas d'usage courants

### Changer le type d'instance
```hcl
# terraform.tfvars
instance_type = "t3.medium"
```
Puis : `terraform apply`

### Restreindre l'accès SSH à votre IP uniquement
```hcl
# terraform.tfvars
allowed_ssh_cidr = ["203.0.113.10/32"]   # Votre IP publique
```

### Activer une IP publique fixe (Elastic IP)
```hcl
# terraform.tfvars
assign_elastic_ip = true
```

### Déployer dans une autre région AWS
```hcl
# terraform.tfvars
aws_region = "us-east-1"
```

---

## 🔒 Bonnes pratiques de sécurité

| ✅ À faire | ❌ À éviter |
|---|---|
| Restreindre `allowed_ssh_cidr` à votre IP | Laisser `0.0.0.0/0` en production |
| Chiffrer les volumes EBS (déjà activé) | Stocker des secrets dans `.tfvars` |
| Ajouter `prevent_destroy = true` en prod | Partager votre fichier `terraform.tfstate` |
| Utiliser un backend S3 pour le state | Supprimer le state manuellement |

---

## 📌 Commandes utiles

```bash
terraform fmt          # Formater les fichiers .tf
terraform validate     # Vérifier la syntaxe
terraform show         # Afficher l'état actuel
terraform output       # Réafficher les outputs
terraform state list   # Lister les ressources gérées
```
