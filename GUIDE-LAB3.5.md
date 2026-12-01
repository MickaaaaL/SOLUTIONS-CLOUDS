# Guide simple — LAB 3.5 Terraform et AWS

Ce document explique simplement le fonctionnement du LAB 3.5 et les commandes utiles.

## 1. Objectif du lab

Le projet crée une instance virtuelle EC2 dans AWS avec :

- un VPC et un subnet déjà existants ;
- une AMI Amazon Linux récupérée automatiquement ;
- un security group qui autorise SSH ;
- une adresse IP publique ;
- des outputs pour retrouver les informations de connexion.

Terraform décrit l'infrastructure dans des fichiers Terraform, puis demande à AWS de la créer.

## 2. Arborescence

    SOLUTIONS-CLOUDS/
    ├── LAB3/
    ├── LAB3.5/
    │   ├── .env
    │   ├── cle_micka.pem
    │   ├── main.tf
    │   ├── outputs.tf
    │   ├── provider.tf
    │   ├── terraform.tfvars
    │   └── variables.tf
    └── GUIDE-LAB3.5.md

Les fichiers .env, .pem et terraform.tfvars peuvent contenir des informations sensibles. Ils ne doivent pas être partagés.

## 3. Rôle des fichiers

- provider.tf configure le provider AWS et la région.
- variables.tf déclare les paramètres configurables.
- terraform.tfvars fournit les valeurs de ces paramètres.
- main.tf récupère les ressources existantes et crée l'infrastructure.
- outputs.tf affiche les informations produites par Terraform.
- .env contient les credentials AWS locaux.
- cle_micka.pem permet de se connecter en SSH à l'instance.

## 4. Qu'est-ce qu'une datasource ?

Une datasource permet de lire une ressource qui existe déjà dans AWS. Elle ne crée pas cette ressource et ne la modifie pas.

On peut la comparer à une recherche :

    Terraform : « Donne-moi les informations de ce subnet. »
    AWS       : « Voici son ID, son VPC et sa zone. »

Une datasource utilise le mot-clé data :

    data "aws_subnet" "main" {
      id = var.subnet_id
    }

La valeur récupérée peut ensuite être utilisée ainsi :

    subnet_id = data.aws_subnet.main.id

Dans main.tf, les datasources récupèrent :

    aws_vpc     → le VPC existant
    aws_subnet  → le subnet existant
    aws_ami     → une image Amazon Linux

Différence importante :

    data     = je lis une ressource existante
    resource = je crée ou je gère une ressource

## 5. Qu'est-ce qu'une AMI ?

AMI signifie Amazon Machine Image. C'est un modèle utilisé pour créer une instance EC2. Elle contient notamment un système d'exploitation et les fichiers nécessaires au démarrage.

On peut comparer une AMI à une image disque prête à installer :

    AMI Amazon Linux  → instance EC2 Amazon Linux
    AMI Ubuntu        → instance EC2 Ubuntu
    AMI Windows       → instance EC2 Windows

Dans main.tf, la datasource aws_ami recherche la dernière AMI Amazon Linux 2023 publiée par Amazon. Les filtres vérifient aussi l'architecture x86_64 et la virtualisation hvm.

L'instance utilise ensuite l'ID trouvé :

    ami = data.aws_ami.amazon_linux.id

Cela évite d'écrire en dur un ancien identifiant ami-....

## 6. Variables et tfvars

Une variable est une valeur configurable :

    variable "instance_type" {
      type    = string
      default = "t2.micro"
    }

Elle est utilisée dans main.tf avec :

    instance_type = var.instance_type

Le fichier terraform.tfvars fournit les valeurs :

    name          = "lab3-5-ec2-micka"
    instance_type = "t2.micro"
    key_name      = "cle_micka"

terraform.tfvars.example est seulement un modèle. Terraform ne le charge pas automatiquement car son nom se termine par .example.

Pour créer le fichier réellement utilisé :

    cp terraform.tfvars.example terraform.tfvars

Variables principales :

| Variable | Rôle | Exemple |
|---|---|---|
| aws_region | Région AWS | eu-west-3 |
| name | Nom de l'instance | lab3-5-ec2-micka |
| instance_type | Type EC2 | t2.micro |
| vpc_id | VPC existant | vpc-... |
| subnet_id | Subnet existant | subnet-... |
| key_name | Key pair AWS | cle_micka |
| ssh_cidr | Adresses autorisées en SSH | 0.0.0.0/0 |

## 7. Le security group

Un security group est un pare-feu virtuel attaché à l'instance :

    Internet ── SSH port 22 ──> Security Group ──> EC2

La règle ingress autorise SSH sur le port 22. La variable ssh_cidr indique quelles adresses peuvent se connecter.

0.0.0.0/0 autorise tout Internet. Pour un vrai serveur, il est préférable de limiter l'accès à son IP publique :

    ssh_cidr = "203.0.113.25/32"

## 8. Les outputs

Un output est une valeur produite par Terraform et affichée à l'utilisateur.

Dans outputs.tf :

    aws_instance.lab3_5.id          → ID AWS
    aws_instance.lab3_5.public_ip   → IP publique
    aws_instance.lab3_5.public_dns  → DNS public

ssh_command construit automatiquement une commande SSH avec le chemin de la clé et l'adresse IP publique.

Les outputs sont affichés à la fin de terraform apply et peuvent être consultés ensuite :

    terraform output
    terraform output public_ip
    terraform output public_dns
    terraform output -raw ssh_command

## 9. Credentials AWS et .env

Le fichier .env sert à authentifier Terraform auprès d'AWS. Il ne sert pas à se connecter en SSH.

Il contient des variables comme :

    AWS_ACCESS_KEY_ID
    AWS_SECRET_ACCESS_KEY
    AWS_DEFAULT_REGION

Terraform ne charge pas automatiquement .env. Depuis le dossier LAB3.5 :

    set -a
    source .env
    set +a

Puis vérifier l'identité AWS :

    aws sts get-caller-identity

Les clés AWS ne doivent jamais être copiées dans terraform.tfvars, provider.tf ou un dépôt Git.

## 10. Connexion SSH

Le fichier .pem est une clé privée utilisée pour se connecter à l'instance. Ses permissions doivent être restrictives :

    chmod 400 cle_micka.pem

Connexion manuelle :

    ssh -i ./cle_micka.pem ec2-user@ADRESSE_IP

Connexion avec l'output Terraform :

    $(terraform output -raw ssh_command)

Les rôles sont différents :

    .env       → authentification de Terraform auprès d'AWS
    cle_*.pem  → authentification SSH sur l'instance EC2

## 11. Procédure complète

Depuis SOLUTIONS-CLOUDS/LAB3.5 :

    set -a
    source .env
    set +a
    terraform init
    terraform plan
    terraform apply
    terraform output

Pour supprimer les ressources du lab :

    terraform destroy

## 12. Exemples de cas d'utilisation

### Changer le type d'instance

Dans terraform.tfvars :

    instance_type = "t3.micro"

Puis :

    terraform plan
    terraform apply

### Changer le nom

    name = "serveur-test"

Ce nom est utilisé pour le tag de l'instance et pour le security group.

### Limiter SSH à son IP

    ssh_cidr = "MON_IP_PUBLIQUE/32"

Cela réduit le nombre d'adresses autorisées à se connecter.

## 13. Erreurs rencontrées

### Credentials AWS introuvables

Erreur possible : no EC2 IMDS role found.

Terraform ne trouve pas les credentials. Charger .env avec source .env ou configurer AWS CLI avec aws configure.

### Description du security group invalide

AWS refuse certains caractères accentués dans la description du security group. Utiliser une description ASCII :

    description = "Autorise la connexion SSH a l instance"

### Permissions de la clé privée trop ouvertes

Erreur possible : UNPROTECTED PRIVATE KEY FILE.

Solution :

    chmod 400 cle_micka.pem

## 14. Vue d'ensemble

    .env
      │
      ├── Credentials AWS
      ▼
    Terraform
      ├── variables.tf + terraform.tfvars
      ├── datasources : VPC, subnet, AMI
      ├── security group
      └── instance EC2
              │
              ▼
          outputs.tf
              ├── instance_id
              ├── public_ip
              ├── public_dns
              └── ssh_command

