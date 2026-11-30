// Les outputs récupèrent les informations produites par les conteneurs de main.tf.
output "container_names" {
  description = "Names of the containers created by the module."
  value       = docker_container.this[*].name
}

output "container_ports" {
  description = "Host ports assigned to the containers."
  value       = [for index in range(var.container_count) : var.starting_port + index]
}
