# Ces variables sont consommées par les ressources de module/main.tf.
variable "image" {
  description = "Docker image to use for the containers."
  type        = string
  default     = "nginx:latest"

  validation {
    condition     = trimspace(var.image) != ""
    error_message = "image must not be empty."
  }
}

variable "container_memory" {
  description = "Container memory limit in bytes. Zero means unlimited."
  type        = number
  default     = 0

  validation {
    condition     = var.container_memory >= 0 && var.container_memory == floor(var.container_memory)
    error_message = "container_memory must be a whole number greater than or equal to 0."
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

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]*$", var.name_prefix))
    error_message = "name_prefix must start with a letter or number and contain only letters, numbers, underscores, dots, or hyphens."
  }
}
