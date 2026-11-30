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

# Replace this source with your classmate's public GitHub repository/module.
module "nginx" {
  source = "github.com/MickaaaaL/SOLUTIONS-CLOUDS//LAB2/module?ref=main"

  image            = "nginx:latest"
  container_memory = 268435456
  privileged       = false
  container_count  = 2
  starting_port    = 8100
  name_prefix      = "lab2-github-nginx"
}

output "container_names" {
  value = module.nginx.container_names
}

output "container_ports" {
  value = module.nginx.container_ports
}
