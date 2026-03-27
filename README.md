# soc-lab-[NOM_ETUDIANT]

Projet: SOC Lab Conteneurisé — Wazuh · Suricata · Grafana · TheHive

But: démarrer rapidement la stack Docker Compose et suivre la procédure de tests.

Prérequis:
- Docker & Docker Compose (v2) installés
- Sur Linux: `sudo sysctl -w vm.max_map_count=262144` (nécessaire pour les indexeurs Elasticsearch utilisés par Wazuh)

Important système:
- `vm.max_map_count=262144` est requis pour l'indexeur Wazuh (Elasticsearch). Voir `docs/vm_max_map_count.md` pour instructions détaillées (Linux, WSL2/Docker Desktop).

Démarrage:

```bash
# copier .env.example -> .env et remplir les variables
docker compose up -d
# vérifier les services
docker compose ps
# vérifier réseaux
docker network ls
```

Fichiers importants:
- `docker-compose.yml` — orchestration principale
- `.env.example` — variables d'environnement (NE PAS COMMITER `.env` réel)
- `wazuh/`, `suricata/`, `grafana/`, `thehive/` — dossiers de configuration
- `rapport/` — rapport final et captures

Prochaine étape: compléter `docker-compose.yml` avec toutes les options demandées (volumes nommés, healthcheck pour Wazuh, réseaux `soc-frontend` et `soc-backend`, pas de secrets en dur).

Tests d'attaque (environnement isolé):

```bash
# Exemple: lancer un scan Nmap
TARGET=127.0.0.1 ./scripts/nmap_scan.sh
# Hydra (exécuter depuis une machine d'attaque isolée)
# TARGET=127.0.0.1 ROCKYOU=/path/to/rockyou.txt ./scripts/hydra_bruteforce.sh
# SQLi demo
# TARGET=http://127.0.0.1 ./scripts/sqli_demo.sh
```

Script d'assistance système
---------------------------
Pour vérifier et appliquer `vm.max_map_count=262144` (pré-requis pour Wazuh/Elasticsearch), utilisez le script fourni :

```bash
sudo bash ./scripts/set_vm_max_map_count.sh
```

Remarques:
- Sur WSL/Docker Desktop, exécutez la commande à l'intérieur de la distribution qui exécute Docker (ex: `wsl -d docker-desktop`).
- Le script essaie d'appliquer la valeur immédiatement et crée `/etc/sysctl.d/99-wazuh.conf` pour la rendre persistante.