# LAB 3.5 — Datasources et outputs

Ce module Terraform conserve le VPC et le subnet existants, récupère le subnet
avec `aws_subnet` et sélectionne automatiquement la dernière AMI Amazon Linux
2023 x86_64 avec `aws_ami`.

Les variables `name` et `instance_type` permettent de configurer le nom et le
type de l'instance. Les outputs `public_ip` et `public_dns` affichent ses
informations réseau publiques.

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```
