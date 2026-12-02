# 1. Репозиторий: название, описание, владелец (provider.owner), лицензия, приватность
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.visibility
  topics      = ["terraform", "iac", "devops", "mirea"]

  auto_init          = true        # первый коммит, чтобы появилась ветка main
  license_template   = var.license # файл LICENSE
  gitignore_template = "Terraform"

  has_issues   = true
  has_projects = true
  has_wiki     = false

  allow_merge_commit     = false
  allow_rebase_merge     = true
  allow_squash_merge     = true
  allow_auto_merge       = true
  delete_branch_on_merge = true

  lifecycle {
    prevent_destroy = true # защита от случайного terraform destroy
  }
}

# Оповещения Dependabot об уязвимых зависимостях
resource "github_repository_vulnerability_alerts" "repo" {
  repository = github_repository.repo.name
  enabled    = true
}

# 2. Ветка по умолчанию
resource "github_branch_default" "main" {
  repository = github_repository.repo.name
  branch     = var.default_branch
}

# 3. Файлы, задающие владельцев каталогов и CI.
#    Создаются до включения защиты ветки, иначе прямой коммит в main был бы запрещён.
resource "github_repository_file" "codeowners" {
  repository          = github_repository.repo.name
  branch              = github_branch_default.main.branch
  file                = ".github/CODEOWNERS"
  content             = file("${path.module}/files/CODEOWNERS")
  commit_message      = "chore: add CODEOWNERS (managed by Terraform)"
  overwrite_on_create = true
}

resource "github_repository_file" "ci" {
  repository          = github_repository.repo.name
  branch              = github_branch_default.main.branch
  file                = ".github/workflows/ci.yml"
  content             = file("${path.module}/files/ci.yml")
  commit_message      = "ci: add build workflow (managed by Terraform)"
  overwrite_on_create = true
  depends_on          = [github_repository_file.codeowners]
}

resource "github_repository_file" "readme" {
  repository          = github_repository.repo.name
  branch              = github_branch_default.main.branch
  file                = "README.md"
  content             = templatefile("${path.module}/files/README.md.tftpl", { repo = var.repo_name, owner = var.github_owner })
  commit_message      = "docs: add README (managed by Terraform)"
  overwrite_on_create = true
  depends_on          = [github_repository_file.ci]
}

# 4. Защита ветки по умолчанию и защита коммитов
resource "github_branch_protection" "main" {
  repository_id = github_repository.repo.node_id
  pattern       = github_branch_default.main.branch

  enforce_admins                  = true # правила действуют и на владельца
  require_signed_commits          = true # защита коммитов: только подписанные (Verified)
  required_linear_history         = true # без merge-коммитов
  allows_force_pushes             = false
  allows_deletions                = false
  require_conversation_resolution = true

  required_status_checks {
    strict   = true
    contexts = ["build"] # задание build из .github/workflows/ci.yml
  }

  required_pull_request_reviews {
    dismiss_stale_reviews           = true
    require_code_owner_reviews      = true # пути из CODEOWNERS меняются только с одобрения владельца
    required_approving_review_count = 0    # единственный участник не может одобрить собственный PR
  }

  depends_on = [github_repository_file.readme]
}

# 5. Участники репозитория и их права чтения/записи
resource "github_repository_collaborator" "members" {
  for_each   = var.collaborators
  repository = github_repository.repo.name
  username   = each.key
  permission = each.value
}

# 6. Webhook для автоматизации процессов
resource "github_repository_webhook" "ci_hook" {
  repository = github_repository.repo.name
  active     = true
  events     = ["push", "pull_request", "release"]

  configuration {
    url          = var.webhook_url
    content_type = "json"
    secret       = var.webhook_secret
    insecure_ssl = false
  }
}
