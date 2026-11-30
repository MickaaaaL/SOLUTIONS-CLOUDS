# LAB3 — Premiers pas avec AWS

Ce lab crée une instance EC2 dans le VPC et le subnet existants fournis par le cours.
Il ne crée pas de nouveau VPC.

## Fichiers

- `provider.tf` configure le provider AWS et sa région.
- `main.tf` vérifie le VPC et le subnet, puis crée le security group et l'instance EC2.
- `variables.tf` contient les paramètres et leurs validations.
- `outputs.tf` affiche l'ID, l'adresse IP publique et la commande SSH.
- `terraform.tfvars.example` montre les valeurs à renseigner sans contenir de secret.

## Credentials AWS

Terraform lit les credentials depuis la configuration AWS CLI ou depuis les variables d'environnement.
Par exemple :

```bash
aws configure
```

Ne commitez jamais une access key, une secret key ou une clé privée SSH.

## Key pair SSH

La variable `key_name` doit correspondre au nom de la key pair déjà créée dans AWS.
La variable `private_key_path` indique à Terraform quelle clé privée utiliser dans l'output SSH.

Copiez et complétez le fichier d'exemple :

```bash
cp terraform.tfvars.example terraform.tfvars
```

## Créer l'instance

Régions autorisées : Irlande (`eu-west-1`), Paris (`eu-west-3`) et Stockholm (`eu-north-1`).

```bash
terraform init
terraform plan
terraform apply
```

Terraform crée une instance `t2.micro` avec l'AMI et le subnet demandés, puis affiche la commande SSH :

```bash
terraform output ssh_command
```

Pour se connecter directement :

```bash
$(terraform output -raw ssh_command)
```

L'utilisateur Amazon Linux demandé par le lab est `ec2-user`.

## Supprimer les ressources

```bash
terraform destroy
```
