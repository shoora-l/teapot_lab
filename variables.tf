variable "service_name" {
  type = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,19}[a-z0-9]$", var.service_name))
    error_message = "service_name must be 2-21 lowercase letters, digits, or hyphens, start with a letter, and end with a letter or digit."
  }
}

variable "region" {
  type = string
}

variable "domain" {
  type = string
}

variable "project_id" {
  type = string
}

variable "zone" {
  type = string
}

