#!/bin/bash
# Tâche 4 — Limitation de trafic
# Attendu : une règle -m limit (10/minute, burst 5) placée AVANT une règle DROP
# inconditionnelle sur le trafic ICMP entrant depuis seed, dans FORWARD (router).
# Exécuté sur verifier via mgmt-network — jamais localement sur router.
set -uo pipefail
source "$(dirname "$0")/common.sh"

ok=true

RULES="$($SSH"$ROUTER_MGMT" "$SUDO iptables -S FORWARD" 2>/dev/null)"

echo "$RULES" | grep -q -- "-m limit" \
  || { echo "FAIL: aucune règle -m limit trouvée sur FORWARD (router)"; ok=false; }

echo "$RULES" | grep -- "-m limit" | grep -q -- "--limit 10/" \
  || { echo "FAIL: le débit limite n'est pas 10/minute"; ok=false; }

# Une rafale de 20 pings (déclenchée depuis seed) doit laisser passer les tout
# premiers puis se faire limiter.
OUT="$($SSH"$SEED_MGMT" "ping -c 20 -i 0.2 -W 1 $ROUTER_INT_IP" 2>&1)"
received=$(echo "$OUT" | grep -oP '\d+(?= received)' || echo 0)
if [ "${received:-0}" -ge 15 ]; then
  echo "FAIL: trop de paquets reçus ($received/20) — la limite ne semble pas appliquée"
  ok=false
fi

$ok
