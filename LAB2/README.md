# Lab 2 — Terraform Docker module

Ce lab transforme le code de Lab 1 en module Terraform réutilisable.

## Paramètres configurables

- `image` : image Docker à utiliser.
- `container_memory` : mémoire maximale par conteneur, en octets.
- `privileged` : active ou non le mode privilégié.
- `container_count` : nombre de conteneurs à créer.
- `starting_port` : port hôte du premier conteneur ; les suivants utilisent `starting_port + 1`, etc.
- `name_prefix` : préfixe des noms générés (`<prefix>-1`, `<prefix>-2`, ...).

Chaque conteneur reçoit le même nom comme hostname Docker. Ce hostname est écrit dans sa page d'accueil Nginx.

## Tester localement

Depuis `LAB2/example` :

```bash
terraform init
terraform plan
terraform apply
```

Avec la configuration fournie, les conteneurs sont accessibles sur les ports `8000`, `8001` et `8002`.

## Réutiliser le module depuis GitHub

Le dossier `terraform_github_micka` montre la référence GitHub :

```hcl
module "nginx" {
  source = "github.com/MickaaaaL/SOLUTIONS-CLOUDS//LAB2/module?ref=main"
}
```

Pour travailler avec le module d'un camarade, remplacer cette URL par son dépôt et son chemin de module, puis exécuter `terraform init` depuis `LAB2/terraform_github_micka`.
