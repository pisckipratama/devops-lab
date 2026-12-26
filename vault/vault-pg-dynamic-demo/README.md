# vault-pg-dynamic-demo

A small Node.js service that never stores a database password. It logs in to
HashiCorp Vault with **AppRole**, asks the **database secrets engine** for a
short-lived PostgreSQL user, renews that lease, and swaps to a new user when the
lease reaches `max_ttl`, when its Vault token is about to expire, or when the user
is revoked. On shutdown it revokes its own lease.

Companion code for the lab guide "PostgreSQL dynamic secrets with Vault".

## Lab layout

| VM | Example IP | Runs |
|---|---|---|
| Vault VM | 10.10.20.10 | Vault (single node) on 8200 |
| DB VM | 10.10.20.20 | PostgreSQL 18 on 5432 |
| App VM | 10.10.20.30 | this app on 127.0.0.1:3000 |

## Install on the App VM (Ubuntu 26.04)

Vault (AppRole `shop-app`, roles `shop-rw` / `shop-rw-short`) and PostgreSQL
(`shopdb`, group roles, `vault_admin`) must already be set up as in the guide.

```bash
sudo apt install -y git nodejs npm
sudo useradd --system --home /opt/shop-app --shell /usr/sbin/nologin shopapp
sudo git clone https://github.com/devtama29/vault-pg-dynamic-demo.git /opt/shop-app
cd /opt/shop-app && sudo npm ci --omit=dev

# AppRole credentials from the Vault admin
sudo mkdir -p /etc/shop-app
echo '<role_id>'   | sudo tee /etc/shop-app/role_id   >/dev/null
echo '<secret_id>' | sudo tee /etc/shop-app/secret_id >/dev/null
sudo chown -R shopapp:shopapp /etc/shop-app /opt/shop-app && sudo chmod 600 /etc/shop-app/*

sudo cp deploy/shop-app.service /etc/systemd/system/
sudo systemctl daemon-reload && sudo systemctl enable --now shop-app
journalctl -u shop-app -f
```

## Configuration (environment variables)

| Variable | Default | Meaning |
|---|---|---|
| `VAULT_ADDR` | `https://vault-lab.example.internal:8200` | Vault address |
| `VAULT_ROLE_ID_FILE` / `VAULT_SECRET_ID_FILE` | `/etc/shop-app/role_id` / `secret_id` | AppRole credentials |
| `DB_ROLE` | `shop-rw` | Vault database role (`shop-rw-short` for the rotation demo) |
| `PGHOST` / `PGDATABASE` | `10.10.20.20` / `shopdb` | PostgreSQL server and database |
| `PGSSLMODE` / `PGSSL_CA` | TLS on, not verified / unset | `disable` turns TLS off; `PGSSL_CA` verifies the server cert |
| `NODE_EXTRA_CA_CERTS` | (set in the unit file) | CA that signed Vault's certificate |
| `PORT` | `3000` | HTTP port, bound to 127.0.0.1 |

## API

```bash
curl -s localhost:3000/whoami     # current Vault-issued DB user and lease time left
curl -s localhost:3000/orders
curl -s -X POST localhost:3000/orders -d '{"customer":"Dewi","item":"Mouse","qty":3}'
```

From a laptop: `ssh -L 3000:127.0.0.1:3000 youruser@<app-vm-ip>` then open http://localhost:3000/orders.

## Update

```bash
cd /opt/shop-app && sudo git pull && sudo npm ci --omit=dev && sudo systemctl restart shop-app
```

Lab code: TLS to PostgreSQL is not certificate-verified by default (Ubuntu's self-signed cert).
Set `PGSSL_CA` for anything beyond a lab.
