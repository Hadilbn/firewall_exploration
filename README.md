# Firewall Exploration Lab — CyberRangeCZ Platform

Adaptation du **SEED Labs Firewall Exploration Lab** (W. Du) pour une exécution et une
correction automatiques sur CyberRangeCZ Platform, sur le même modèle que le dépôt
`return_to_libc` (topologie + flags anti-triche + provisioning Ansible + vérification
automatique par script).

## Portée retenue (volontairement simple)

Le TP original comporte 5 tâches. Pour que la mise en place et la correction automatique
restent simples, seules les tâches qui se vérifient facilement en ligne de commande
(sortie de `iptables`, `conntrack`, résultat d'une commande réseau) sont **notées
automatiquement**. Les tâches qui demandent de compiler un module noyau ou de lire un
rapport libre restent **manuelles / bonus**.

| Tâche                                              | Mode de correction         | Inclus |
|-----------------------------------------------------|-----------------------------|--------|
| Tâche 1 — Module noyau (LKM) + Netfilter             | Bonus, lecture du rapport   | optionnel |
| Tâche 2.A — Protéger le routeur                      | **Automatique**             | oui |
| Tâche 2.B — Protéger le réseau interne (FORWARD)     | **Automatique**             | oui |
| Tâche 2.C — Protéger les serveurs internes           | **Automatique**             | oui |
| Tâche 3 — Connection tracking + firewall stateful    | **Automatique**             | oui |
| Tâche 4 — Limitation de trafic (`limit`)             | **Automatique**             | oui |
| Tâche 5 — Répartition de charge (`statistic`)        | Bonus, lecture du rapport   | optionnel |

Ce découpage peut être élargi plus tard (il suffit d'ajouter un niveau dans
`training.json` et un script dans
`provisioning/roles/seed_firewall_verifier/files/checks/`).

## Topologie

6 machines, conformes à la Figure 1 du sujet officiel, avec deux adaptations
volontaires :

- `seed` (10.9.0.5) — réseau externe `10.9.0.0/24`. Fusionne les deux rôles que le
  sujet original répartit entre la VM hôte (10.9.0.1) et le conteneur `HostA`
  (10.9.0.5, voir `docker-compose.yml` du Labsetup officiel) : ici, une seule VM
  CyberRangeCZ fait tout (Tâche 1 — module noyau — comme les Tâches 2 à 5 — attaques
  réseau contre `router`).
- `router` — une interface sur chaque réseau (10.9.0.11 / 192.168.60.11), comme le
  service `Router` du Labsetup officiel.
- `hostB`, `hostC`, `hostD` (192.168.60.5/6/7) — réseau interne `192.168.60.0/24`.
  Correspondent à `Host1`/`Host2`/`Host3` du Labsetup officiel. `hostB` (192.168.60.5)
  est le seul serveur telnet censé rester joignable depuis l'extérieur à la Tâche 2.C ;
  les trois sont nécessaires pour la répartition de charge de la Tâche 5 (bonus).
- `verifier` (10.250.0.9, **demandé explicitement** : correction isolée) — n'existe pas
  dans le sujet SEED Labs. Ajouté pour que toute la correction automatique tourne sur
  une machine à laquelle l'étudiant n'a **aucun accès**, voir section suivante.

Correspondance avec les noms du Labsetup officiel : `HostA` → `seed`, `Host1/2/3` →
`hostB`/`hostC`/`hostD`, `Router` → `router`.

## Fichiers du dépôt

- `topology.yml` — les 6 machines et les 3 réseaux (dont `mgmt-network`, réservé à la
  correction)
- `variables.yml` — un flag aléatoire par tâche notée
- `training.json` — les niveaux, le barème et les indices
- `provisioning/roles/seed_firewall/` — rôle Ansible pour les VMs de l'étudiant (seed,
  router, hostB, hostC, hostD) : paquets, sources du module noyau et du filtre
  netfilter (reprises telles quelles du Labsetup officiel), compte restreint pour les
  demandes du verifier, commande `verify-task`
- `provisioning/roles/seed_firewall_verifier/` — rôle Ansible pour le nœud `verifier`
  SEUL : scripts de correction, flags, génération des clés SSH
- `provisioning/playbook.yml` — joue `seed_firewall_verifier` **avant**
  `seed_firewall` (ordre important, voir commentaire en tête du fichier)

## Vérification automatique — isolée sur une VM dédiée

Demande explicite : la correction ne doit pas tourner sur une machine que l'étudiant
peut toucher, et il ne doit recevoir que les flags depuis cette machine. Architecture
retenue :

- Un 6ᵉ nœud, **`verifier`**, n'a **aucune interface** sur `external-network` ni
  `internal-network` : il est injoignable depuis les machines du TP. Il n'a de
  présence que sur **`mgmt-network`** (10.250.0.0/24), un réseau sur lequel
  l'étudiant n'a ni route, ni compte, ni clé.
- Le verifier lit l'état réel du firewall (`iptables -S`, `conntrack -L` sur
  `router`) et déclenche les commandes de test (`ping`/`nc` depuis `seed` ou
  `hostB`) lui-même, via SSH sur `mgmt-network`, avec sa propre clé et un compte
  restreint (`r2llab_ro`, droits sudo limités à ces deux commandes de lecture).
- L'étudiant, lui, ne dispose que d'une seule commande, sur `seed` et `router` :

  ```
  verify-task <n>
  ```

  Cette commande n'est qu'un **client SSH** vers le verifier, avec une clé qui ne
  peut déclencher qu'un seul script côté serveur (`ForceCommand` sur le compte
  `r2llab_trigger`, `no-pty`, pas de redirection de port). L'étudiant ne peut donc
  **ni obtenir de shell sur le verifier, ni lire les scripts de correction, ni lire
  `secrets.json`** — seule la sortie du script (succès/échec + flag) lui revient.
- Le script serveur (`verify-dispatch` + `checks/check_taskN.sh`) **rejoue
  réellement** la configuration demandée plutôt que de se fier à une déclaration de
  l'étudiant, puis n'affiche le flag de `variables.yml` que si le résultat est
  correct — même philosophie que `return_to_libc`, en ajoutant cette fois l'isolation
  physique de la correction sur sa propre VM.

## Licences

Basé sur le SEED Labs *Firewall Exploration Lab*, Copyright © 2006–2021 Wenliang Du,
sous licence CC BY-NC-SA 4.0 — voir `LICENSE-SEED-Labs.md` et `ATTRIBUTION.txt`. Le
code d'intégration CyberRangeCZ (topologie, provisioning, scripts de vérification) de
ce dépôt est sous licence MIT — voir `LICENSE`.
