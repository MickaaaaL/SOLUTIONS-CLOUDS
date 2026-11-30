# Terraform — mini-cours CLI

Terraform décrit l'infrastructure dans des fichiers `.tf`, puis compare cette description avec l'infrastructure réelle.

## 1. Préparer et vérifier le projet

Initialiser le dossier Terraform et télécharger les providers nécessaires.

```bash
terraform init
```

Mettre automatiquement les fichiers Terraform au bon format.

```bash
terraform fmt
```

Vérifier que la configuration est syntaxiquement correcte.

```bash
terraform validate
```

## 2. Prévisualiser les changements

Afficher ce que Terraform prévoit de créer, modifier ou supprimer, sans rien appliquer.

```bash
terraform plan
```

Créer un plan sauvegardé dans un fichier, utile pour l'appliquer exactement ensuite.

```bash
terraform plan -out=tfplan
```

Afficher un plan sauvegardé de façon lisible.

```bash
terraform show tfplan
```

## 3. Appliquer les changements

Demander une confirmation avant de créer ou modifier l'infrastructure.

```bash
terraform apply
```

Appliquer directement sans demander de confirmation — à utiliser avec prudence.

```bash
terraform apply -auto-approve
```

Appliquer exactement le plan sauvegardé précédemment.

```bash
terraform apply tfplan
```

## 4. Consulter l'état Terraform

Afficher l'état actuel connu par Terraform.

```bash
terraform show
```

Lister les ressources suivies dans l'état Terraform.

```bash
terraform state list
```

Afficher les détails d'une ressource précise.

```bash
terraform state show <adresse_ressource>
```

Afficher les valeurs de sortie déclarées dans la configuration.

```bash
terraform output
```

Afficher une seule sortie.

```bash
terraform output <nom_de_la_sortie>
```

## 5. Détruire l'infrastructure

Supprimer toute l'infrastructure gérée par ce projet, par exemple à la fin d'un LAB.

```bash
terraform destroy
```

Supprimer sans demander de confirmation — à utiliser uniquement si la cible est certaine.

```bash
terraform destroy -auto-approve
```

## 6. Cibler une ressource précise

Créer ou modifier une ressource précise ainsi que ses dépendances.

```bash
terraform apply -target=<adresse_ressource>
```

Supprimer une ressource précise ainsi que ses dépendances nécessaires.

```bash
terraform destroy -target=<adresse_ressource>
```

`-target` est utile pour un dépannage ponctuel, mais à éviter en usage normal : il peut produire un état partiellement mis à jour ou un drift. Préférer généralement `terraform plan`, puis `terraform apply`.

## 7. Variables et fichiers de variables

Fournir une valeur de variable directement en ligne de commande.

```bash
terraform plan -var="region=eu-west-3"
```

Charger un fichier de variables précis.

```bash
terraform plan -var-file="dev.tfvars"
```

Utiliser automatiquement un fichier nommé `terraform.tfvars` ou `*.auto.tfvars`.

```bash
terraform plan
```

## 8. Workspaces

Lister les environnements Terraform disponibles.

```bash
terraform workspace list
```

Créer un environnement séparé, par exemple pour le développement.

```bash
terraform workspace new dev
```

Changer d'environnement actif.

```bash
terraform workspace select dev
```

Afficher l'environnement actif.

```bash
terraform workspace show
```

## Workflow conseillé

À exécuter avant chaque changement important :

```bash
terraform fmt
terraform init
terraform validate
terraform plan
terraform apply
```

Règle simple : `plan` permet de vérifier, `apply` applique, et `destroy` supprime.

## 9. Les fichiers importants

Terraform lit tous les fichiers qui se terminent par `.tf` dans le dossier courant.

| Fichier | Rôle |
|---|---|
| `main.tf` | Ressources principales de l'infrastructure. |
| `variables.tf` | Déclaration des variables d'entrée. |
| `terraform.tfvars` | Valeurs des variables d'un environnement. Ne pas y mettre de secrets dans Git. |
| `outputs.tf` | Valeurs affichées après un `apply`, comme une IP ou une URL. |
| `providers.tf` | Configuration du provider et de la version Terraform. |
| `locals.tf` | Valeurs calculées et réutilisables localement. |
| `data.tf` | Lecture d'une ressource existante, sans la créer. |
| `terraform.tfstate` | État Terraform. Il peut contenir des données sensibles : ne pas le modifier à la main. |

### Fichiers créés ou modifiés par Terraform

`terraform init` crée généralement `.terraform/` et `.terraform.lock.hcl`.

`terraform apply` crée ou met à jour `terraform.tfstate`, qui représente ce que Terraform connaît de l'infrastructure.

`terraform plan -out=tfplan` crée le fichier binaire `tfplan`, réutilisable avec `terraform apply tfplan`.

Dans Git, on ignore généralement les fichiers générés et les variables sensibles :

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
tfplan
```

## 10. Mini-exemple complet

Dans `main.tf`, déclarer une ressource qui crée un fichier local :

```hcl
resource "local_file" "bonjour" {
  filename = "${path.module}/bonjour.txt"
  content  = "Bonjour Terraform !"
}
```

Initialiser, vérifier et appliquer la configuration :

```bash
terraform init
terraform plan
terraform apply
```

La ressource est adressée avec son type et son nom : `local_file.bonjour`.

```bash
terraform state show local_file.bonjour
```

Détruire ensuite le fichier créé par Terraform :

```bash
terraform destroy
```

## 11. Variables et sorties : exemple simple

Déclarer une variable dans `variables.tf` :

```hcl
variable "message" {
  type    = string
  default = "Bonjour"
}
```

Utiliser cette variable dans `main.tf` :

```hcl
resource "local_file" "message" {
  filename = "${path.module}/message.txt"
  content  = var.message
}
```

Afficher une valeur après l'application dans `outputs.tf` :

```hcl
output "fichier_cree" {
  value = local_file.message.filename
}
```

Remplacer la valeur par ligne de commande :

```bash
terraform apply -var="message=Bonjour depuis la CLI"
```

## 12. Provider, resource et data source

Un provider est le plugin qui permet à Terraform de communiquer avec un service, par exemple AWS, Azure, Google Cloud ou un fichier local.

Une `resource` est un objet que Terraform crée et gère. Une `data` permet de lire une information existante sans créer la ressource.

```hcl
data "local_file" "existant" {
  filename = "exemple.txt"
}
```

## 13. Extensions et outils utiles

Dans VS Code, installer l'extension **HashiCorp Terraform** pour obtenir la coloration HCL, l'auto-complétion, le formatage et les diagnostics.

`terraform fmt` formate le code ; `terraform validate` vérifie la configuration ; `tflint` peut détecter des erreurs et mauvaises pratiques liées aux providers.

Pour connaître la version installée et les providers utilisés :

```bash
terraform version
terraform providers
```

Une extension VS Code améliore l'édition, tandis qu'un provider Terraform est le plugin qui permet de gérer un service réel.

## 14. Bonnes pratiques à retenir

- Toujours exécuter `terraform plan` avant `terraform apply`.
- Ne jamais modifier `terraform.tfstate` manuellement.
- Ne pas versionner les secrets, le state ou les fichiers `.tfvars` sensibles.
- Utiliser un state distant et verrouillé pour un travail en équipe.
- Éviter `-target` sauf pour un dépannage ciblé.
- Vérifier attentivement les suppressions annoncées par le plan.

## 15. Les méta-arguments

Les méta-arguments sont des options spéciales reconnues directement par Terraform. Ils ne décrivent pas le contenu d'une ressource, mais indiquent à Terraform comment la créer, la répéter, la relier ou la remplacer.

### `count` : créer plusieurs exemplaires

Créer exactement trois ressources identiques. Terraform les adresse avec un index : `local_file.exemple[0]`, `local_file.exemple[1]`, etc.

```hcl
resource "local_file" "exemple" {
  count    = 3
  filename = "fichier-${count.index}.txt"
  content  = "Fichier numéro ${count.index}"
}
```

`count` est pratique lorsque les instances sont presque identiques et qu'un simple index suffit.

### `for_each` : créer une ressource pour chaque élément

Créer une ressource pour chaque nom d'une liste convertie en ensemble. Les ressources sont adressées par clé, par exemple `local_file.utilisateur["alice"]`.

```hcl
variable "utilisateurs" {
  type    = set(string)
  default = ["alice", "bob"]
}

resource "local_file" "utilisateur" {
  for_each = var.utilisateurs
  filename = "${each.key}.txt"
  content  = "Bonjour ${each.key}"
}
```

`for_each` est souvent préférable à `count` lorsque chaque instance possède un nom ou une clé stable.

### `depends_on` : déclarer une dépendance explicite

Indiquer qu'une ressource doit attendre une autre ressource, même si Terraform ne détecte pas automatiquement le lien dans les attributs.

```hcl
resource "local_file" "configuration" {
  filename = "configuration.txt"
  content  = "Configuration prête"

  depends_on = [local_file.base]
}
```

À utiliser uniquement lorsque la dépendance n'est pas déjà visible dans une référence comme `local_file.base.filename`.

### `provider` : choisir un provider précis

Utiliser une configuration particulière d'un provider, par exemple une seconde région AWS.

```hcl
resource "aws_s3_bucket" "backup" {
  provider = aws.backup
  bucket   = "mon-bucket-backup"
}
```

Le provider `aws.backup` doit avoir été configuré au préalable dans le bloc `provider` correspondant.

### `lifecycle` : contrôler le cycle de vie

Empêcher Terraform de supprimer une ressource protégée.

```hcl
resource "aws_s3_bucket" "important" {
  bucket = "mon-bucket-important"

  lifecycle {
    prevent_destroy = true
  }
}
```

Créer la nouvelle ressource avant de supprimer l'ancienne lors d'un remplacement.

```hcl
resource "aws_instance" "serveur" {
  # ... autres paramètres ...

  lifecycle {
    create_before_destroy = true
  }
}
```

Ignorer une modification d'un attribut géré par un autre outil. À utiliser avec prudence, car Terraform ne signalera plus cette différence.

```hcl
resource "aws_instance" "serveur" {
  # ... autres paramètres ...

  lifecycle {
    ignore_changes = [tags]
  }
}
```

### Résumé rapide

| Méta-argument | Utilité |
|---|---|
| `count` | Répéter une ressource avec des index numériques. |
| `for_each` | Répéter une ressource avec des clés stables. |
| `depends_on` | Ajouter une dépendance explicite. |
| `provider` | Choisir une configuration de provider. |
| `lifecycle` | Contrôler création, remplacement, suppression et changements ignorés. |
