#!/bin/bash
# Tâche 2.A — Protéger le routeur
# Attendu : depuis l'extérieur (seed, 10.9.0.5), le ping vers le routeur passe ;
# tout le reste (telnet, nc) vers le routeur échoue.
# Exécuté sur verifier : se connecte à seed via mgmt-network pour déclencher le test.
set -uo pipefail
source "$(dirname "$0")/common.sh"

ok=true

$SSH"$SEED_MGMT" "ping -c 2 -W 2 $ROUTER_EXT_IP" >/dev/null 2>&1 \
  || { echo "FAIL: ping router (devrait passer)"; ok=false; }

$SSH"$SEED_MGMT" "nc -z -w 2 $ROUTER_EXT_IP 23" >/dev/null 2>&1 \
  && { echo "FAIL: telnet router (devrait être bloqué)"; ok=false; }

$ok
