# k3s on Civo with Terraform

Creates a managed k3s cluster in Civo's Jakarta region, inside its own network and behind a restrictive firewall.

| Setting | Value |
| --- | --- |
| Region | `JKT1` (Jakarta) |
| Network (VPC) | `piscki-kube`, `10.10.30.0/24` |
| k3s version | `1.36.7-k3s1` |
| Nodes | 2 × `g4s.kube.medium` (2 vCPU, 4 GB RAM, 50 GB disk each) |
| Network plugin | Cilium |

## Structure

```text
.
├── main.tf                    Connects the three modules
├── variables.tf               Settings and their defaults
├── outputs.tf
├── providers.tf
├── versions.tf
├── terraform.tfvars.example
├── modules/
│   ├── network/               The network
│   ├── firewall/              The firewall and its rules
│   └── k3s-cluster/           The cluster and its node pool
└── tests/                     Offline tests with a mocked provider
```

## Usage

You need Terraform 1.14 or later, the Civo CLI and `kubectl`. Terraform signs in with `CIVO_TOKEN` or the credentials saved by the Civo CLI.

1. Copy the example settings, then replace the sample address with your own public IP (`curl -4 -s https://ifconfig.me`).

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Create the cluster. A first run should show `3 to add, 0 to change, 0 to destroy`.

   ```bash
   terraform init
   terraform plan -out=k3s.tfplan
   terraform apply k3s.tfplan
   ```

3. Connect to it.

   ```bash
   civo kubernetes config piscki-kube --region JKT1 --save --switch
   kubectl get nodes
   ```

Run the tests with `terraform test`. They need no credentials and create nothing. To delete everything, run `terraform destroy`.

## Security

- **Kubernetes API (6443):** reachable only from `api_allowed_cidrs` and the network itself. The variable is required, and `0.0.0.0/0` is rejected. If your IP changes, update it and apply again.
- **HTTP and HTTPS:** closed until you set `web_allowed_cidrs`.
- **Kubeconfig:** not stored in the Terraform state. The Civo CLI fetches it.
- **State:** stored locally and ignored by Git. Use a remote backend with locking if more than one person runs this.

## Changing the cluster

- **k3s version:** list versions with `civo kubernetes versions`, then change `kubernetes_version`. The upgrade happens in place. Prefer versions marked `stable`.
- **Node count:** change `node_count`. The pool is resized in place.
- **Node size, network range and network plugin:** the provider can't change these on an existing cluster. Recreate the cluster instead.
