#!/bin/bash
# Tâche 3 — Firewall stateful (conntrack)
# Attendu : règles conntrack (ESTABLISHED,RELATED + NEW sur SYN), interne -> extérieur
# autorisé cette fois, et conntrack -L sur router montre bien l'état ESTABLISHED
# pendant une connexion active.
# Exécuté sur verifier : lit l'état de router et déclenche le trafic via mgmt-network
# (le verifier n'est JAMAIS sur external/internal-network lui-même).
set -uo pipefail
source "$(dirname "$0")/common.sh"

ok=true

# 1) le FORWARD de router doit utiliser conntrack (lu à distance via mgmt, pas localement)
$SSH"$ROUTER_MGMT" "$SUDO iptables -S FORWARD" 2>/dev/null | grep -q -- "-m conntrack" \
  || { echo "FAIL: aucune règle -m conntrack sur FORWARD (router)"; ok=false; }

# 2) interne -> extérieur doit maintenant être autorisé
$SSH"$HOSTB_MGMT" "ping -c 2 -W 2 $SEED_IP" >/dev/null 2>&1 \
  || { echo "FAIL: interne -> extérieur devrait passer (stateful)"; ok=false; }

# 3) une connexion TCP initiée de l'intérieur doit apparaître ESTABLISHED dans conntrack
$SSH"$HOSTB_MGMT" "nc -w 3 $SEED_IP 23 </dev/null" >/dev/null 2>&1 &
sleep 1
$SSH"$ROUTER_MGMT" "$SUDO conntrack -L" 2>/dev/null | grep -q "ESTABLISHED" \
  || { echo "FAIL: aucune connexion ESTABLISHED observée dans conntrack -L (router)"; ok=false; }
wait

$ok
