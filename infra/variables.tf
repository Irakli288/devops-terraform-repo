variable "github_token" {
  description = "Токен GitHub (права repo, admin:repo_hook, workflow)"
  type        = string
  sensitive   = true
}

variable "github_owner" {
  description = "Владелец репозитория (пользователь или организация)"
  type        = string
  default     = "Irakli288"
}

variable "repo_name" {
  description = "Название репозитория"
  type        = string
  default     = "devops-terraform-repo"
}

variable "repo_description" {
  description = "Описание репозитория"
  type        = string
  default     = "Репозиторий, созданный и настроенный Terraform (ПР 7.1, Инструменты DevOps)"
}

variable "visibility" {
  description = "Приватность репозитория: public или private"
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.visibility)
    error_message = "visibility должен быть public или private."
  }
}

variable "license" {
  description = "Шаблон лицензии (ключ из https://api.github.com/licenses)"
  type        = string
  default     = "mit"
}

variable "default_branch" {
  description = "Ветка по умолчанию"
  type        = string
  default     = "main"
}

variable "collaborators" {
  description = "Участники репозитория: логин => уровень доступа (pull, triage, push, maintain, admin)"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for p in values(var.collaborators) : contains(["pull", "triage", "push", "maintain", "admin"], p)])
    error_message = "Допустимые уровни доступа: pull, triage, push, maintain, admin."
  }
}

variable "webhook_url" {
  description = "Адрес, на который GitHub отправляет события"
  type        = string
  default     = "https://example.com/hooks/github"
}

variable "webhook_secret" {
  description = "Секрет для подписи доставок webhook (заголовок X-Hub-Signature-256)"
  type        = string
  sensitive   = true
}
