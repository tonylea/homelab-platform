variable "name" {
  description = "Name of the repository"
  type        = string
}

variable "description" {
  description = "One-line description of the repository"
  type        = string
}

variable "template_repository" {
  description = "Repository of this account that the repository is created from"
  type        = string
}
