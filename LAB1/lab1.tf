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

# Pull the official Nginx image from Docker Hub.
resource "docker_image" "nginx" {
  name = "nginx:latest"
}

# Create an Nginx container and publish Docker port 80 on localhost:8000.
resource "docker_container" "nginx" {
  image = docker_image.nginx.image_id
  name  = "terraform-nginx"

  ports {
    internal = 80
    external = 8000
  }
}
