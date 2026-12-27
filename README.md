# DevOps Lab

Hands-on labs in infrastructure as code, configuration management, Kubernetes, GitOps and secrets management. I use this repository to build, test and document the tools and patterns I work with as a DevOps Engineer.

> These labs are for learning and proof-of-concept work. Review the [security notes](#security-notes) before reusing any of the code.

## Featured labs

### Highly available HashiCorp Vault

A three-node Vault cluster on Civo with Raft storage. Terraform provisions the network, firewall and virtual machines. Ansible installs Vault, sets up TLS, initializes and unseals the cluster, and uses keepalived to point a shared IP address at the active node.

[Infrastructure and guide](vault/vault-ha-raft) · [Ansible playbooks](ansible/02-vault-cluster)

### GitOps platform on Civo Kubernetes

Terraform creates the cluster and bootstraps Argo CD. An app-of-apps then deploys ingress-nginx, cert-manager, Prometheus and Grafana, OpenBao and sample applications in order, using sync waves with automated pruning and self-healing.

[View the lab](gitops/civo-gitops-platform)

### Kubernetes with Cilium and Gateway API

Bash scripts that bootstrap a two-node kubeadm cluster on Ubuntu. Cilium replaces kube-proxy with eBPF and provides layer 2 load balancing and Gateway API routing.

[View the lab](kubernetes/vanilla-setup)

### Dynamic PostgreSQL credentials with Vault

A Node.js service that stores no database password. It logs in to Vault with AppRole, requests a short-lived PostgreSQL user, renews the lease and rotates to a new user when needed.

[View the lab](vault/vault-pg-dynamic-demo)

## All labs

| Area | Lab | What it covers |
| --- | --- | --- |
| Ansible | [WordPress](ansible/01-install-wordpress) | WordPress on Nginx, MariaDB and PHP, deployed through a Jenkins pipeline |
| Ansible | [Vault cluster](ansible/02-vault-cluster) | Vault, keepalived and HAProxy roles for the high-availability lab |
| GitOps | [Civo GitOps platform](gitops/civo-gitops-platform) | Terraform, Argo CD app-of-apps, TLS, monitoring and secret injection |
| Kubernetes | [Circuit breaker](kubernetes/circuit-breaker) | Failure isolation between two services, using NGINX, Redis and PostgreSQL |
| Kubernetes | [NGINX](kubernetes/nginx) | A basic Deployment, Service and TLS Ingress |
| Kubernetes | [Vanilla setup](kubernetes/vanilla-setup) | kubeadm, containerd, Cilium and Gateway API |
| Terraform | [GCP networking](terraform/gcp) | VPC networks, subnets and input variables |
| Terraform | [GCP instances](terraform/gcp-02/01-create-instances) | Compute Engine, networking, storage and an Ansible playbook |
| Terraform | [GCP modules](terraform/gcp-02/02-using-modules) | Reusable modules with a separate development environment |
| Vault | [High availability with Raft](vault/vault-ha-raft) | Infrastructure for a three-node Vault cluster |
| Vault | [Dynamic PostgreSQL credentials](vault/vault-pg-dynamic-demo) | AppRole, the database secrets engine and lease renewal |
| Go | [Language exercises](golang) | Go fundamentals and the standard library |

## Repository structure

```text
.
├── ansible/       Playbooks and roles
├── gitops/        Argo CD applications and cluster bootstrap
├── golang/        Go exercises
├── kubernetes/    Manifests and cluster setup scripts
├── terraform/     Google Cloud infrastructure
└── vault/         Vault infrastructure and demo application
```

## Getting started

1. Clone the repository.

   ```bash
   git clone https://github.com/pisckipratama/devops-lab.git
   cd devops-lab
   ```

2. Open the lab you want to run. If it has a README, follow the instructions there.
3. Replace the example values, such as IP addresses, domains, project IDs and SSH key names, with your own.
4. For Terraform labs, review the output of `terraform plan` before you apply it.

You need only the tools for the lab you choose, such as Terraform, Ansible, `kubectl` or Node.js. The cloud labs require a Google Cloud or Civo account.

**Before you run these labs**

- **Vault cluster:** the guide in `vault/vault-ha-raft` refers to an `ansible/` folder. In this repository, that folder is `ansible/02-vault-cluster`.
- **Vanilla Kubernetes:** the guide uses different script names. Its `01-setup-node.sh` is `install-master.sh`, which runs on both nodes. Its `02-init-master-cilium-gateway.sh` is `install-worker.sh`, which runs only on the control plane node.
- **GitOps platform:** Argo CD syncs from [a separate repository](https://github.com/devtama29/civo-gitops-platform) by default. To deploy your own copy, change `gitops_repo_url` and the `repoURL` values in `argocd-apps`.

## Security notes

- Some labs contain sample passwords or simplified settings, such as open firewall rules. Change them before using the code outside a lab.
- Never commit credentials, private keys, Terraform state, Vault unseal keys or root tokens.
- Cloud resources cost money while they exist. Destroy them when you finish a lab.

## Author

**Piscki Febiryansyah Pratama**, DevOps Engineer

[Website](https://pisckipratama.github.io/) · [LinkedIn](https://www.linkedin.com/in/pisckipratama) · [Credly](https://www.credly.com/users/piscki-pratama)
