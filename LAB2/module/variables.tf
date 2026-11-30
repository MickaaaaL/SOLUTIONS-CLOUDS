# Ces variables sont consommées par les ressources de module/main.tf.
variable "image" {
  description = "Docker image to use for the containers."
  type        = string
  default     = "nginx:latest"
}

variable "container_memory" {
  description = "Container memory limit in bytes. Zero means unlimited."
  type        = number
  default     = 0

  validation {
    condition     = var.container_memory >= 0
    error_message = "container_memory must be greater than or equal to 0."
  }
}

variable "privileged" {
  description = "Whether the containers should run in privileged mode."
  type        = bool
  default     = false
}

variable "container_count" {
  description = "Number of containers to create."
  type        = number
  default     = 1

  validation {
    condition     = var.container_count >= 1 && var.container_count == floor(var.container_count)
    error_message = "container_count must be a positive whole number."
  }
}

variable "starting_port" {
  description = "Host port assigned to the first container; subsequent containers use the next ports."
  type        = number
  default     = 8000

  validation {
    condition     = var.starting_port >= 1 && var.starting_port <= 65535 && var.starting_port == floor(var.starting_port)
    error_message = "starting_port must be a whole number between 1 and 65535."
  }
}

variable "name_prefix" {
  description = "Prefix used to generate container names."
  type        = string
  default     = "terraform-nginx"
}
