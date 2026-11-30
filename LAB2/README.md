# Lab 2 — Terraform Docker module

Ce lab transforme le code de Lab 1 en module Terraform réutilisable.

## Organisation des fichiers

```text
LAB2/
├── module/
│   ├── main.tf       # crée l'image et les conteneurs Docker
│   ├── variables.tf  # déclare et valide les paramètres
│   └── outputs.tf    # retourne les noms, hostnames et ports
├── example/
│   └── main.tf       # utilise le module local ../module
└── terraform_github_micka/
    ├── main.tf       # utilise le module depuis GitHub
    └── .terraform.lock.hcl # verrouille la version du provider
```

Dans le Lab 1, [lab1.tf](../LAB1/lab1.tf) créait directement une image et un conteneur Nginx.
Dans le Lab 2, cette logique est déplacée dans `module/` afin de pouvoir être réutilisée.

Le fichier `example/main.tf` fournit les valeurs et appelle le module local. Le fichier
`terraform_github_micka/main.tf` fait la même chose, mais télécharge le module depuis GitHub.

## Pourquoi le fichier s'appelle `main.tf` ?

`main.tf` est un nom choisi par convention pour le fichier principal. Terraform lit automatiquement
tous les fichiers qui se terminent par `.tf` dans le dossier courant : le nom `main.tf` n'est donc
pas obligatoire.

Le fichier pourrait aussi s'appeler `lab2.tf` et Terraform fonctionnerait exactement de la même façon.
Ici, `main.tf` signifie simplement : « configuration principale de ce dossier ».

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
