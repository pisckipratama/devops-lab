# Vault lab on Civo

This project builds a small, highly available [HashiCorp Vault](https://developer.hashicorp.com/vault) lab in the Civo cloud.

- **Terraform** creates the infrastructure: network, firewall and 7 VMs.
- **Ansible** installs the software on those VMs: Vault, keepalived and HAProxy.

> This is a learning lab, not a production setup. See [Security notes](#security-notes).

## Architecture

```mermaid
flowchart TB
    you["Your Mac<br/>Terraform, SSH"]
    users["Internet users"]

    subgraph net["Civo JKT1 · network vault-labnet · 10.10.20.0/24"]
        jump["jumphost<br/>Debian 13 · public IP<br/>runs Ansible"]
        ha["vault-haproxy<br/>HAProxy · public IP"]

        subgraph cluster["Vault cluster"]
            vip(["Shared IP 10.10.20.100<br/>vault.pisckilab.internal"])
            v1["vault-01"]
            v2["vault-02"]
            v3["vault-03"]
        end

        app["app-01<br/>nothing installed yet"]
        db["db-01<br/>nothing installed yet"]
    end

    you -->|"SSH 22"| jump
    users -->|"80, 443"| ha
    jump -->|"SSH 22"| cluster
    jump -->|"SSH 22"| ha
    jump -->|"SSH 22"| app
    jump -->|"SSH 22"| db
    ha -.->|"not configured yet"| vip
    vip -->|"8200, active node only"| v1
    v1 <-->|"Raft 8201"| v2
    v2 <-->|"Raft 8201"| v3
    v1 <-->|"Raft 8201"| v3
```

How to read it:

- **You enter through `jumphost`.** The Vault, database and app VMs have no public IP.
- **The three Vault nodes copy their data to each other** (Raft). One is active and the others stand by. The cluster keeps working if one node fails.
- **`10.10.20.100` always points to the active Vault node.** keepalived moves it when the active node changes. The diagram shows `vault-01` as active, but it can be any of the three.
- **HAProxy is installed but not configured**, so it doesn't forward traffic yet.

### Virtual machines

| VM | CPU / RAM / disk | OS | Public IP | Login | Tags |
|---|---|---|---|---|---|
| `jumphost` | 1 / 1 GB / 25 GB | Debian 13 | Yes | SSH key | `dev` |
| `vault-haproxy` | 1 / 2 GB / 25 GB | Ubuntu 26.04 | Yes | Password | `dev`, `haproxy` |
| `vault-01`, `-02`, `-03` | 2 / 4 GB / 50 GB | Ubuntu 26.04 | No | Password | `dev`, `vault` |
| `db-01` | 1 / 2 GB / 25 GB | Ubuntu 26.04 | No | Password | `dev`, `db` |
| `app-01` | 1 / 2 GB / 25 GB | Ubuntu 26.04 | No | Password | `dev`, `app` |

The username is `civo` on every VM. Civo generates the passwords and chooses the private IPs.

## Project files

```
.
├── versions.tf, providers.tf   Which provider and region to use
├── variables.tf                Settings you can change
├── main.tf                     Calls the network and firewall modules
├── instances.tf                The list of VMs. Start here to add or change one
├── outputs.tf                  What Terraform prints at the end (the IPs)
├── modules/
│   ├── network/                Builds one network
│   ├── firewall/               Builds one firewall and its rules
│   └── instance/               Builds one VM
├── scripts/init.sh.tftpl       Runs once on each new VM: creates an SSH key
├── ssh/
│   ├── config                  SSH shortcuts for your Mac
│   └── jumphost_config         SSH shortcuts for the jumphost
└── ansible/
    ├── inventory.ini           The IP of each server
    ├── group_vars/vault.yml    Vault settings: version, domain, shared IP
    ├── site.yml                Playbook: builds the Vault cluster
    ├── haproxy.yml             Playbook: installs HAProxy
    └── roles/                  The steps the playbooks run
```

### How the Terraform files connect

A module is like a function. The files in the main folder call it with real values, and it returns outputs such as an ID.

```mermaid
flowchart LR
    vars["variables.tf<br/>settings"] --> main["main.tf"]
    main --> network["modules/network"]
    network -->|"network id"| firewall["modules/firewall"]
    main --> firewall
    list["instances.tf<br/>list of VMs"] --> instance["modules/instance<br/>runs once per VM"]
    network -->|"network id"| instance
    firewall -->|"firewall id"| instance
    instance -->|"IPs"| out["outputs.tf"]
```

## Build it from zero

### Before you start

You need:

- Terraform 1.14 or newer, and the [Civo CLI](https://www.civo.com/docs/overview/civo-cli) logged in to your account. Terraform uses the same login.
- An SSH key at `~/.ssh/id_ed25519`, uploaded to Civo with the name `piscki-mac`. To use another name, change `ssh_key_name` in `variables.tf`.

The VMs cost money for as long as they exist, so [delete them](#delete-everything) when you're done.

### 1. Create the infrastructure

Run on your Mac, in this folder:

```bash
terraform init
```

```bash
terraform apply
```

Read the plan before typing `yes`. For a new lab it should say `9 to add, 0 to change, 0 to destroy`: 7 VMs, 1 network and 1 firewall.

### 2. Fill in the IPs

Civo gives out new IPs on every build. Show them:

```bash
terraform output instances
```

Then update these three files:

| File | What to fill in |
|---|---|
| `ansible/inventory.ini` | Private IPs of the Vault nodes and `vault-haproxy` |
| `ssh/config` | **Public** IP of `jumphost`, private IPs of the others |
| `ssh/jumphost_config` | Private IPs |

No VM may use `10.10.20.100`, because that's the shared Vault IP.

### 3. Prepare the jumphost

Copy the SSH shortcuts and the playbooks to it:

```bash
scp -F ssh/config ssh/jumphost_config jumphost:.ssh/config
```

```bash
scp -F ssh/config -r ansible jumphost:
```

Log in:

```bash
ssh -F ssh/config jumphost
```

**On the jumphost**, install Ansible:

```bash
sudo apt update && sudo apt install -y ansible
```

Give the jumphost's SSH key access to each server. Repeat this for `vault-02`, `vault-03` and `vault-haproxy`:

```bash
ssh-copy-id vault-01
```

It asks for that VM's password. Get it **on your Mac** with:

```bash
civo instance password vault-01
```

### 4. Install the software

On the jumphost, check that Ansible can reach every server:

```bash
cd ~/ansible && ansible all -m ping
```

Build the Vault cluster:

```bash
ansible-playbook site.yml
```

Install HAProxy:

```bash
ansible-playbook haproxy.yml
```

### 5. Save the Vault keys

The Vault playbook writes its secrets to `~/ansible/secrets/` on the jumphost:

| File | What it is |
|---|---|
| `vault-init.json` | 5 unseal keys and the root token |
| `ca.key`, `ca.crt` | The private certificate authority (CA) |
| `keepalived.pass` | Password shared by the keepalived nodes |

**Copy them somewhere safe, such as a password manager.** Vault shows the unseal keys only once. If you lose them, nobody can open the data again after the nodes restart.

### 6. Check that it works

On any Vault node:

```bash
VAULT_ADDR=https://vault.pisckilab.internal:8200 vault status
```

`Initialized: true` and `Sealed: false` mean it's ready.

To open the Vault web page from your Mac, start a tunnel and leave it running:

```bash
ssh -F ssh/config -L 8200:10.10.20.100:8200 jumphost
```

Then open <https://localhost:8200>. The browser warns about the certificate because it doesn't know this lab's private CA.

## Everyday tasks

### Connect to a VM

```bash
ssh -F ssh/config vault-01
```

From your Mac this asks for the VM's password. From the jumphost, `ssh vault-01` uses its SSH key.

### Unseal Vault after a restart

Vault locks (seals) itself whenever it restarts. If `vault-init.json` is still on the jumphost, run `ansible-playbook site.yml` again. Otherwise, run this on the sealed node 3 times, with a different unseal key each time:

```bash
VAULT_ADDR=https://127.0.0.1:8200 vault operator unseal
```

### Add or change a VM

Edit the list in `instances.tf`, then run `terraform plan`. Read the result before applying:

| The plan says | Meaning |
|---|---|
| `will be created` | A new VM |
| `updated in-place` | The VM keeps its data |
| `must be replaced`, `destroyed` | **The VM and its data are deleted** |

### Delete everything

This permanently deletes all 7 VMs and their data, including Vault. Save the contents of `secrets/` first if you need them.

```bash
terraform destroy
```

## Problems you may meet

| Problem | Cause and fix |
|---|---|
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | A rebuilt VM reused an old IP. If you did rebuild it, run `ssh-keygen -R <ip>` and connect again |
| `the 'cidr_v4' field is immutable` | Civo can't change the range of an existing network. It has to be destroyed and created again |
| `region_feature_not_supported` | Something isn't available in JKT1, such as choosing a VM's private IP |
| `already has Vault data that this playbook did not create` | A safety stop that protects an existing Vault. Use new VMs |
| Your editor shows an error but `terraform validate` succeeds | The editor's information is old. Reload its window |
| The init script didn't run | It only runs when a VM is first created |

## Security notes

- **SSH (22) is open to the whole internet.** Limit it to your own IP in `terraform.tfvars`:

  ```hcl
  ssh_allowed_cidrs = ["YOUR_IP/32", "10.10.20.0/24"]
  ```

- **The jumphost is the most sensitive VM.** Its key gives root access to the servers, and it holds the Vault secrets. After backing them up, delete `vault-init.json` from it.
- **Never commit** `terraform.tfstate`, `terraform.tfvars` or `ansible/secrets/`. They're already in `.gitignore`.
- **Don't change things in the Civo dashboard.** The next `terraform apply` would undo it. Change the code instead.
