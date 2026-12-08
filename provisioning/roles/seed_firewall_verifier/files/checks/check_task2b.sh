#!/bin/bash
# Tâche 2.B — Protéger le réseau interne (chaîne FORWARD, sens du trafic)
# Attendu : extérieur -> interne (ping) BLOQUÉ ; interne -> extérieur (ping) OK ;
# extérieur -> routeur (ping) toujours OK (hérité de la 2.A).
# Exécuté sur verifier : déclenche les tests via mgmt-network depuis seed et hostB.
set -uo pipefail
source "$(dirname "$0")/common.sh"

ok=true

$SSH"$SEED_MGMT" "ping -c 2 -W 2 $HOSTB_IP" >/dev/null 2>&1 \
  && { echo "FAIL: extérieur -> interne devrait être bloqué"; ok=false; }

$SSH"$HOSTB_MGMT" "ping -c 2 -W 2 $SEED_IP" >/dev/null 2>&1 \
  || { echo "FAIL: interne -> extérieur devrait passer"; ok=false; }

$SSH"$SEED_MGMT" "ping -c 2 -W 2 $ROUTER_EXT_IP" >/dev/null 2>&1 \
  || { echo "FAIL: ping routeur devrait toujours passer"; ok=false; }

$ok
