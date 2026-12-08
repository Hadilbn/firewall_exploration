#!/bin/bash
# Tâche 2.C — Protéger les serveurs internes
# Attendu : seul hostB:23 (telnet) est joignable depuis l'extérieur ;
# hostC:23 reste bloqué depuis l'extérieur ; les hôtes internes
# s'accèdent librement entre eux ; aucun accès interne -> extérieur.
# Exécuté sur verifier via mgmt-network.
set -uo pipefail
source "$(dirname "$0")/common.sh"

ok=true

$SSH"$SEED_MGMT" "nc -z -w 2 $HOSTB_IP 23" >/dev/null 2>&1 \
  || { echo "FAIL: extérieur -> hostB:23 devrait passer"; ok=false; }

$SSH"$SEED_MGMT" "nc -z -w 2 $HOSTC_IP 23" >/dev/null 2>&1 \
  && { echo "FAIL: extérieur -> hostC:23 devrait être bloqué"; ok=false; }

$SSH"$HOSTB_MGMT" "nc -z -w 2 $HOSTC_IP 23" >/dev/null 2>&1 \
  || { echo "FAIL: interne -> interne (hostB->hostC) devrait passer"; ok=false; }

$SSH"$HOSTB_MGMT" "ping -c 2 -W 2 $SEED_IP" >/dev/null 2>&1 \
  && { echo "FAIL: interne -> extérieur devrait être bloqué dans cette tâche"; ok=false; }

$ok
