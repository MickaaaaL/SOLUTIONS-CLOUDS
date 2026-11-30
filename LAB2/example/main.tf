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
  value = module.nginx.container_names
}

output "container_ports" {
  value = module.nginx.container_ports
}
