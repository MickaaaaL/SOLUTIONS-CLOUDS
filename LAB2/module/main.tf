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
  name       = "${var.name_prefix}-${count.index + 1}"
  memory     = var.container_memory
  privileged = var.privileged

  ports {
    # Le port 80 est celui exposé par Nginx dans le conteneur.
    # Le port externe commence à var.starting_port puis augmente avec count.index.
    internal = 80
    external = var.starting_port + count.index
  }
}
