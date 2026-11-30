terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

resource "docker_image" "this" {
  # `var.image` vient de variables.tf et définit l'image téléchargée par Docker.
  name = var.image
}

resource "docker_container" "this" {
  # Une instance de cette ressource est créée pour chaque valeur de count.index.
  count = var.container_count

  # L'image du conteneur est liée à l'image téléchargée ci-dessus.
  image = docker_image.this.image_id
  # Le nom et le port changent pour chaque conteneur créé.
  name     = "${var.name_prefix}-${count.index + 1}"
  hostname = "${var.name_prefix}-${count.index + 1}"
  memory   = var.container_memory

  privileged = var.privileged

  lifecycle {
    precondition {
      condition     = var.starting_port + var.container_count - 1 <= 65535
      error_message = "starting_port plus container_count must not exceed port 65535."
    }
  }

  ports {
    # Le port 80 est celui exposé par Nginx dans le conteneur.
    # Le port externe commence à var.starting_port puis augmente avec count.index.
    internal = 80
    external = var.starting_port + count.index
  }

  # Remplace la page d'accueil Nginx par une page qui affiche le hostname
  # défini ci-dessus. Chaque conteneur reçoit donc son propre hostname.
  upload {
    content = <<-HTML
      <!doctype html>
      <html lang="fr">
        <head><meta charset="utf-8"><title>LAB2 Nginx</title></head>
        <body>
          <h1>Serveur Nginx du LAB2</h1>
          <p>Hostname du conteneur : <strong>${var.name_prefix}-${count.index + 1}</strong></p>
        </body>
      </html>
    HTML
    file    = "/usr/share/nginx/html/index.html"
  }
}
