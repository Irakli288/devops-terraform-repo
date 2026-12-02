terraform {
  required_version = ">= 1.6"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.6"
    }
  }
}

# Токен не хранится в коде: провайдер получает его из var.github_token,
# значение передаётся через переменную окружения TF_VAR_github_token.
provider "github" {
  token = var.github_token
  owner = var.github_owner
}
