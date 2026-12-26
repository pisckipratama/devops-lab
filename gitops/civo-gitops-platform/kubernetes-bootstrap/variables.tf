variable "kubeconfig_path" {
  description = "Path to your Civo cluster kubeconfig file"
  type        = string
  default     = "C:/Users/lenovo/Downloads/civo-devops-lab-dev-kubeconfig"
}

variable "gitops_repo_url" {
  description = "Your Git repository URL containing ArgoCD Application manifests"
  type        = string
  default     = "https://github.com/devtama29/civo-gitops-platform.git"
}

variable "gitops_target_revision" {
  description = "Branch or tag ArgoCD should track"
  type        = string
  default     = "main"
}