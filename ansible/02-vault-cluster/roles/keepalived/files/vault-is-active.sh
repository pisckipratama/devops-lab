#!/bin/sh
# Succeeds only on the active, unsealed Vault node, so the IP follows the leader.
code=$(curl -s -m 2 -o /dev/null -w '%{http_code}' https://127.0.0.1:8200/v1/sys/health)
[ "$code" = "200" ]
