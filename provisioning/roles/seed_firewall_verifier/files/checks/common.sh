# Adresses communes à tous les check_task*.sh — ce fichier est sourcé, pas exécuté.
#
# Deux familles d'adresses :
#  - *_MGMT  : interface de gestion (réseau mgmt-network, 10.250.0.0/24), utilisée par
#              le verifier pour se connecter en SSH à chaque hôte. L'étudiant n'a ni
#              route ni clé vers ce réseau.
#  - les autres : adresses "du TP" (external-network / internal-network), celles que
#              l'étudiant connaît et configure — ce sont elles qu'on utilise comme
#              cible dans les commandes ping/nc/telnet pour tester son firewall.
SEED_MGMT="10.250.0.5"
ROUTER_MGMT="10.250.0.11"
HOSTB_MGMT="10.250.0.6"
HOSTC_MGMT="10.250.0.7"
HOSTD_MGMT="10.250.0.8"

ROUTER_EXT_IP="10.9.0.11"
ROUTER_INT_IP="192.168.60.11"
SEED_IP="10.9.0.5"
HOSTB_IP="192.168.60.5"
HOSTC_IP="192.168.60.6"
HOSTD_IP="192.168.60.7"

SSH_KEY="/opt/r2llab/verifier_to_hosts_key"
SSH_USER="r2llab_ro"   # compte restreint sur seed/router/hostB/hostC/hostD, jamais root
SSH="ssh -i $SSH_KEY -o ConnectTimeout=3 -o BatchMode=yes -o StrictHostKeyChecking=accept-new ${SSH_USER}@"

# ping et nc tournent sans sudo (binaires setuid / cap_net_raw côté Debian/Ubuntu) ;
# seules iptables -S et conntrack -L exigent le sudo restreint posé par seed_firewall.
SUDO="sudo"
