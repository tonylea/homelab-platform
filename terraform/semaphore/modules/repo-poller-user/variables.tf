variable "project_id" {
  description = "Semaphore project the user may run tasks in"
  type        = number
}

variable "username" {
  description = "Login name of the user"
  type        = string
}

variable "password" {
  description = "Password of the user, written to Semaphore and never stored in state"
  type        = string
  sensitive   = true
  ephemeral   = true
}
