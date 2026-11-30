# Ces variables sont consommées par les ressources de module/main.tf.
variable "image" {
  description = "Image Docker utilisée pour créer les conteneurs."
  type        = string
  default     = "nginx:latest"

  validation {
    condition     = trimspace(var.image) != ""
    error_message = "L'image Docker ne doit pas être vide."
  }
}

variable "container_memory" {
  description = "Limite de mémoire de chaque conteneur, en octets. La valeur 0 signifie aucune limite."
  type        = number
  default     = 0

  validation {
    condition     = var.container_memory >= 0 && var.container_memory == floor(var.container_memory)
    error_message = "La mémoire doit être un nombre entier supérieur ou égal à 0."
  }
}

variable "privileged" {
  description = "Indique si les conteneurs doivent fonctionner en mode privilégié."
  type        = bool
  default     = false
}

variable "container_count" {
  description = "Nombre de conteneurs Docker à créer."
  type        = number
  default     = 1

  validation {
    condition     = var.container_count >= 1 && var.container_count == floor(var.container_count)
    error_message = "Le nombre de conteneurs doit être un nombre entier positif."
  }
}

variable "starting_port" {
  description = "Port de la machine utilisé par le premier conteneur. Les conteneurs suivants utilisent les ports suivants."
  type        = number
  default     = 8000

  validation {
    condition     = var.starting_port >= 1 && var.starting_port <= 65535 && var.starting_port == floor(var.starting_port)
    error_message = "Le port de départ doit être un nombre entier compris entre 1 et 65535."
  }
}

variable "name_prefix" {
  description = "Préfixe utilisé pour générer les noms et les hostnames des conteneurs."
  type        = string
  default     = "terraform-nginx"

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9_.-]*$", var.name_prefix))
    error_message = "Le préfixe doit commencer par une lettre ou un chiffre et ne contenir que des lettres, chiffres, underscores, points ou tirets."
  }
}
