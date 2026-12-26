// shop-app: demo Node.js service that gets PostgreSQL credentials from Vault
// (AppRole login + database secrets engine), renews the lease, and swaps
// credentials when they reach max_ttl or are revoked.
'use strict';
const http = require('node:http');
const fs = require('node:fs');
const { Pool } = require('pg');

const cfg = {
  vaultAddr: process.env.VAULT_ADDR || 'https://vault-lab.example.internal:8200',
  roleId: fs.readFileSync(process.env.VAULT_ROLE_ID_FILE || '/etc/shop-app/role_id', 'utf8').trim(),
  secretId: fs.readFileSync(process.env.VAULT_SECRET_ID_FILE || '/etc/shop-app/secret_id', 'utf8').trim(),
  dbRole: process.env.DB_ROLE || 'shop-rw',
  pgHost: process.env.PGHOST || '10.10.20.20',
  pgDatabase: process.env.PGDATABASE || 'shopdb',
  // TLS to PostgreSQL. The lab server uses Ubuntu's self-signed certificate, so the
  // certificate is not verified unless PGSSL_CA points at a CA file you trust.
  pgSsl: process.env.PGSSLMODE === 'disable' ? false
    : process.env.PGSSL_CA ? { ca: fs.readFileSync(process.env.PGSSL_CA, 'utf8') }
    : { rejectUnauthorized: false },
  port: Number(process.env.PORT || 3000),
};

const log = (...a) => console.log(new Date().toISOString(), ...a);

let token = null;
let tokenExpiresAt = 0;
let pool = null;
let lease = null;          // { id, username, ttl, expiresAt }
let renewTimer = null;
let rotating = null;

// ---- Vault HTTP API ------------------------------------------------------
async function vault(method, path, body) {
  const headers = { 'Content-Type': 'application/json' };
  if (token && path !== 'auth/approle/login') headers['X-Vault-Token'] = token;
  const res = await fetch(`${cfg.vaultAddr}/v1/${path}`, {
    method, headers, body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = {};
  try { json = text ? JSON.parse(text) : {}; } catch { json = { errors: [text] }; }
  if (!res.ok) throw new Error(`Vault ${method} ${path} -> ${res.status}: ${(json.errors || []).join('; ')}`);
  return json;
}

const tokenLeft = () => tokenExpiresAt - Date.now();

// A lease can never outlive the token that created it, so log in again
// whenever the current token would not last as long as the next lease.
async function ensureToken(minValidMs = 60_000) {
  if (token && tokenLeft() > minValidMs) return;
  const r = await vault('POST', 'auth/approle/login', { role_id: cfg.roleId, secret_id: cfg.secretId });
  token = r.auth.client_token;
  tokenExpiresAt = Date.now() + r.auth.lease_duration * 1000;
  log(`Vault login ok (AppRole), token valid ${r.auth.lease_duration}s`);
}

// ---- Credential lifecycle ------------------------------------------------
async function rotateCredentials(reason) {
  await ensureToken((lease ? lease.ttl * 1000 : 0) + 60_000);
  const r = await vault('GET', `database/creds/${cfg.dbRole}`);
  const newPool = new Pool({
    host: cfg.pgHost, database: cfg.pgDatabase, ssl: cfg.pgSsl,
    user: r.data.username, password: r.data.password,
    max: 5, idleTimeoutMillis: 30_000,
  });
  newPool.on('error', (e) => log('pool error:', e.code || e.message));
  await newPool.query('select 1');                       // fail fast if the login does not work
  const oldPool = pool;
  pool = newPool;
  lease = { id: r.lease_id, username: r.data.username, ttl: r.lease_duration,
            expiresAt: Date.now() + r.lease_duration * 1000 };
  log(`DB credentials ${reason}: user=${lease.username} ttl=${lease.ttl}s`);
  if (oldPool) oldPool.end().catch(() => {});
  scheduleRenew();
}

function rotate(reason) {                                // one rotation at a time
  if (!rotating) rotating = rotateCredentials(reason).finally(() => { rotating = null; });
  return rotating;
}

function scheduleRenew() {
  clearTimeout(renewTimer);
  const wait = Math.max(5_000, Math.min(((lease.expiresAt - Date.now()) * 2) / 3,
                                        tokenLeft() - 5 * 60_000));
  renewTimer = setTimeout(renewOrRotate, wait);
}

async function renewOrRotate() {
  try {
    if (tokenLeft() < 10 * 60_000) {                     // token ends soon: its leases end with it
      return rotate('rotated (new Vault token)');
    }
    const r = await vault('PUT', 'sys/leases/renew', { lease_id: lease.id, increment: lease.ttl });
    if (r.lease_duration < lease.ttl) {                  // capped by max_ttl or the token's end: switch now
      log(`lease capped by max_ttl or token lifetime (${r.lease_duration}s left), rotating`);
      return rotate('rotated (max_ttl reached)');
    }
    lease.expiresAt = Date.now() + r.lease_duration * 1000;
    log(`lease renewed: user=${lease.username} +${r.lease_duration}s`);
    scheduleRenew();
  } catch (e) {
    log('renew failed:', e.message);
    rotate('replaced (renew failed)').catch((e2) => {
      log('rotate failed:', e2.message);
      renewTimer = setTimeout(renewOrRotate, 10_000);
    });
  }
}

// Errors that mean "this login no longer works": bad password / role gone,
// session terminated by Vault's revocation SQL, or connection closed.
const RETRYABLE = new Set(['28P01', '28000', '57P01']);
async function query(sql, params) {
  try {
    return await pool.query(sql, params);
  } catch (e) {
    if (!RETRYABLE.has(e.code) && !/terminat/i.test(e.message)) throw e;
    log(`query failed (${e.code || e.message}), getting new credentials`);
    await rotate('replaced (revoked or expired)');
    return pool.query(sql, params);
  }
}

// ---- HTTP API ------------------------------------------------------------
const server = http.createServer(async (req, res) => {
  const send = (code, obj) => {
    res.writeHead(code, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(obj, null, 2) + '\n');
  };
  try {
    if (req.method === 'GET' && req.url === '/health') return send(200, { ok: true });
    if (req.method === 'GET' && req.url === '/whoami') {
      const r = await query('select current_user as db_user, now() as at');
      return send(200, { ...r.rows[0], vault_role: cfg.dbRole,
        lease_expires_in_s: Math.round((lease.expiresAt - Date.now()) / 1000) });
    }
    if (req.method === 'GET' && req.url === '/orders') {
      const r = await query('select id, customer, item, qty, created_by, created_at from orders order by id');
      return send(200, r.rows);
    }
    if (req.method === 'POST' && req.url === '/orders') {
      let body = '';
      for await (const chunk of req) body += chunk;
      const { customer, item, qty } = JSON.parse(body || '{}');
      const r = await query(
        'insert into orders (customer, item, qty) values ($1, $2, $3) returning *', [customer, item, qty]);
      return send(201, r.rows[0]);
    }
    return send(404, { error: 'not found' });
  } catch (e) {
    log('request error:', e.message);
    return send(500, { error: e.message });
  }
});

(async () => {
  await rotate('issued');
  server.listen(cfg.port, '127.0.0.1', () =>
    log(`shop-app listening on 127.0.0.1:${cfg.port}, Vault role ${cfg.dbRole}`));
})().catch((e) => { log('startup failed:', e.message); process.exit(1); });

for (const sig of ['SIGINT', 'SIGTERM']) {
  process.on(sig, async () => {
    log('shutting down, revoking DB lease');
    clearTimeout(renewTimer);
    try { if (lease) await vault('PUT', 'sys/leases/revoke', { lease_id: lease.id }); }
    catch (e) { log('revoke failed:', e.message); }
    if (pool) await pool.end().catch(() => {});
    process.exit(0);
  });
}
