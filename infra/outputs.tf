output "html_url" {
  value = github_repository.repo.html_url
}

output "ssh_clone_url" {
  description = "Адрес для git clone по SSH"
  value       = github_repository.repo.ssh_clone_url
}

output "default_branch" {
  value = github_branch_default.main.branch
}

output "webhook_id" {
  value = github_repository_webhook.ci_hook.id
}
