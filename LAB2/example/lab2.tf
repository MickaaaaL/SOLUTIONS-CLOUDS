terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Cet exemple appelle le module local situé dans ../module.
# Les valeurs ci-dessous remplacent les valeurs par défaut de module/variables.tf.
module "nginx" {
  source = "../module"

  image            = "nginx:latest"
  container_memory = 268435456
  privileged       = false
  container_count  = 3
  starting_port    = 8000
  name_prefix      = "lab2-nginx"
}

output "container_names" {
  # Cet output récupère la liste produite par module/outputs.tf.
  value = module.nginx.container_names
}

output "container_ports" {
  # Cet output récupère les ports calculés par le module.
  value = module.nginx.container_ports
}
