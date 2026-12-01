# LAB 4 — Remote State et Workspaces Terraform

## Configuration créée dans ce dossier

Les fichiers Terraform du LAB 4 sont maintenant présents :

- `provider.tf` : provider AWS et backend S3/DynamoDB ;
- `main.tf` : datasources, security group, Launch Template et ASG ;
- `variables.tf` : variables générales et tailles minimum/maximum de l'ASG ;
- `outputs.tf` : nom de l'ASG, Launch Template, tailles et IDs d'instances ;
- `fr.tfvars` : minimum 1 et maximum 2 ;
- `de.tfvars` : minimum 2 et maximum 3.

Le workspace `germany` est un nom d'environnement Terraform. Il n'utilise pas
automatiquement une région AWS allemande : les deux fichiers `.tfvars` utilisent
actuellement `eu-west-3`, comme demandé par la configuration du lab.

Ce lab consiste à faire évoluer le LAB 3 pour utiliser un état Terraform
distant dans S3, puis à gérer plusieurs environnements avec des workspaces et
un Auto Scaling Group.

## 1. Objectif du LAB 4

Dans le LAB 3, Terraform créait une instance EC2 individuelle.

Dans le LAB 4, on utilise un Auto Scaling Group, ou ASG :

    LAB 3
      └── une instance EC2

    LAB 4
      └── Auto Scaling Group
            ├── nombre minimum configurable
            └── nombre maximum configurable

Le lab doit permettre de créer :

    Workspace france
      ├── minimum : 1 instance
      └── maximum : 2 instances

    Workspace germany
      ├── minimum : 2 instances
      └── maximum : 3 instances

## 2. Arborescence prévue

    SOLUTIONS-CLOUDS/
    ├── LAB3/
    ├── LAB3.5/
    └── LAB4/
        ├── .env
        ├── fr.tfvars
        ├── de.tfvars
        ├── main.tf
        ├── outputs.tf
        ├── provider.tf
        ├── variables.tf
        └── README.md

Les fichiers .env et les fichiers contenant des credentials ne doivent jamais être
partagés ou poussés sur GitHub.

## 3. Qu'est-ce que le Remote State ?

Terraform conserve un état de l'infrastructure dans un fichier appelé
terraform.tfstate.

Cet état permet à Terraform de savoir :

- quelles ressources existent ;
- quels sont leurs identifiants AWS ;
- quelles valeurs ont été utilisées ;
- quelles modifications doivent être effectuées.

Normalement, cet état est local :

    LAB4/
    └── terraform.tfstate

Avec un Remote State, l'état est stocké à distance dans AWS S3 :

    S3
    └── terraform-state-w9e85
        └── état Terraform

Cela permet à plusieurs utilisateurs ou ordinateurs de travailler avec le même
état.

## 4. Configuration du backend S3

Le backend S3 sera configuré dans un bloc Terraform :

    terraform {
      backend "s3" {
        bucket         = "terraform-state-w9e85"
        key            = "global/s3/student_21/terraform.tfstate"
        region         = "eu-west-3"
        dynamodb_table = "terraform-up-and-running-locks"
        encrypt        = true
      }
    }

Rôle de chaque paramètre :

- bucket : nom du bucket S3 qui stocke l'état ;
- key : chemin de l'état dans le bucket ;
- region : région AWS du bucket ;
- dynamodb_table : table utilisée pour verrouiller l'état ;
- encrypt : chiffre l'état dans S3.

Le bucket S3 et la table DynamoDB doivent déjà exister avant terraform init.

## 5. Rôle de DynamoDB

DynamoDB sert à verrouiller l'état Terraform.

Exemple :

    Utilisateur A → verrouille l'état
    Utilisateur B → doit attendre
    Utilisateur A → termine
    Utilisateur B → peut travailler

Cela évite que deux commandes terraform apply modifient le même état en même
temps.

## 6. Migrer l'état local vers S3

Avant la migration :

    Ordinateur local
    └── terraform.tfstate

Après la migration :

    AWS S3
    └── terraform-state-w9e85
        └── global/s3/student_21/terraform.tfstate

Depuis le dossier LAB4 :

    set -a
    source .env
    set +a
    terraform init

Terraform peut demander si l'état local doit être migré vers le nouveau backend.
Répondre yes uniquement après avoir vérifié le bucket et la table DynamoDB.

Il est recommandé de conserver une sauvegarde de l'ancien état local avant la
migration.

## 7. Remplacer l'instance par un Auto Scaling Group

Dans le LAB 3, on utilisait généralement :

    resource "aws_instance" "ec2" {
      ...
    }

Dans le LAB 4, on utilise généralement deux éléments :

    Launch Template
            │
            ▼
    Auto Scaling Group

### Launch Template

Le Launch Template est le modèle de fabrication d'une instance EC2.

Il contient notamment :

- l'AMI ;
- le type d'instance ;
- la key pair ;
- le security group ;
- les tags.

### Auto Scaling Group

L'Auto Scaling Group utilise le Launch Template pour créer et maintenir le
nombre d'instances demandé.

    Launch Template
            │
            ▼
    Auto Scaling Group
            ├── Instance 1
            ├── Instance 2
            └── Instance 3 éventuelle

L'ASG peut recréer une instance si elle tombe en panne.

## 8. Variables min et max

Il faut déclarer des variables pour rendre l'ASG configurable :

    variable "asg_min_size" {
      description = "Nombre minimum d'instances."
      type        = number
    }

    variable "asg_max_size" {
      description = "Nombre maximum d'instances."
      type        = number
    }

Puis les utiliser dans l'ASG :

    resource "aws_autoscaling_group" "app" {
      min_size = var.asg_min_size
      max_size = var.asg_max_size
    }

Il est aussi possible d'ajouter desired_capacity, qui indique le nombre
d'instances souhaité immédiatement.

## 9. Fichier fr.tfvars

Le fichier fr.tfvars contient les valeurs de l'environnement France :

    asg_min_size = 1
    asg_max_size = 2

Cela signifie :

    France
      ├── minimum : 1 instance
      └── maximum : 2 instances

Les fichiers fr.tfvars et de.tfvars ne sont pas chargés automatiquement. Il faut
les préciser avec l'option -var-file.

## 10. Workspace france

Un workspace possède son propre état Terraform.

Créer et sélectionner le workspace France :

    terraform workspace new france
    terraform workspace select france

Vérifier le workspace actif :

    terraform workspace show

Puis vérifier et déployer :

    terraform plan -var-file="fr.tfvars"
    terraform apply -var-file="fr.tfvars"

Le workspace France utilise donc :

    asg_min_size = 1
    asg_max_size = 2

## 11. Fichier de.tfvars

Le fichier de.tfvars contient les valeurs de l'environnement Germany :

    asg_min_size = 2
    asg_max_size = 3

Cela signifie :

    Germany
      ├── minimum : 2 instances
      └── maximum : 3 instances

## 12. Workspace germany

Créer le workspace Germany :

    terraform workspace new germany
    terraform workspace select germany

Vérifier le workspace actif :

    terraform workspace show

Puis déployer avec le fichier allemand :

    terraform plan -var-file="de.tfvars"
    terraform apply -var-file="de.tfvars"

Les deux workspaces utilisent le même code Terraform, mais chacun possède son
propre état et ses propres valeurs.

    france
      └── min = 1, max = 2

    germany
      └── min = 2, max = 3

## 13. Workspace et région AWS

Le nom germany ne change pas automatiquement la région AWS.

Si le provider utilise :

    region = "eu-west-3"

alors le workspace germany utilise également eu-west-3.

Le workspace sépare l'état Terraform, mais ne change pas la région.

Pour utiliser réellement une région allemande, il faudrait configurer par exemple
eu-central-1 et disposer d'un VPC, d'un subnet et d'une key pair dans cette
région.

## 14. Procédure complète

### Initialiser et migrer l'état

    set -a
    source .env
    set +a

    terraform init

### Déployer l'environnement France

    terraform workspace new france
    terraform workspace select france
    terraform plan -var-file="fr.tfvars"
    terraform apply -var-file="fr.tfvars"

### Déployer l'environnement Germany

    terraform workspace new germany
    terraform workspace select germany
    terraform plan -var-file="de.tfvars"
    terraform apply -var-file="de.tfvars"

### Changer d'environnement

    terraform workspace select france
    terraform workspace select germany

Toujours vérifier le workspace avant un apply :

    terraform workspace show

## 15. Résumé visuel

    Backend distant
    │
    ├── S3
    │   └── stocke les états Terraform
    │
    └── DynamoDB
        └── verrouille les états pendant les opérations

    Code Terraform commun
    │
    ├── Workspace france
    │   ├── fr.tfvars
    │   ├── min = 1
    │   └── max = 2
    │
    └── Workspace germany
        ├── de.tfvars
        ├── min = 2
        └── max = 3

## 16. Commande de suppression

Pour supprimer les ressources du workspace actuellement sélectionné :

    terraform destroy -var-file="fr.tfvars"

ou :

    terraform destroy -var-file="de.tfvars"

Il faut impérativement vérifier le workspace avant de lancer cette commande.

    terraform workspace show

La commande terraform destroy supprime les ressources gérées par Terraform dans
le workspace actif.

