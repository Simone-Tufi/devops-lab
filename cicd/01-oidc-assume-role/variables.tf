variable "region" {
  type    = string
  default = "us-east-1"
}

variable "github_owner" {
  type        = string
  description = "Utente o organizzazione GitHub proprietaria del repo"
}

variable "github_repo" {
  type        = string
  description = "Nome del repository (senza owner)"
}

variable "create_oidc_provider" {
  type        = bool
  default     = true
  description = "false se l'OIDC provider di GitHub esiste già nell'account"
}
