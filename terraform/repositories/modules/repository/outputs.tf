output "name" {
  description = "Name of the repository"
  value       = github_repository.repository.name
}

output "ssh_clone_url" {
  description = "SSH URL the repository is cloned from"
  value       = github_repository.repository.ssh_clone_url
}
