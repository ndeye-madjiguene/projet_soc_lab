# Étapes de simulation d'attaque (Nmap, Brute-force SSH, SQLi)

<!-- Versioning -->
Version: Finale — 2026-03-27

Important: n'exécutez ces commandes que dans votre environnement Docker isolé (vos conteneurs). Usage légal et académique uniquement.

1) Reconnaissance — Nmap (scan SYN)
- Objectif : détecter les services exposés sur l'hôte Docker
- Exemple de commande (depuis la machine attaquante ou l'hôte) :

```bash
TARGET=<IP_DE_L_HOTE_DOCKER>
nmap -sS -p 1-10000 -T4 -Pn $TARGET -oA results/nmap_scan
```

Notes et bonnes pratiques :
- Utiliser `-oA` pour enregistrer les résultats (`.nmap`, `.gnmap`, `.xml`) dans `results/`.
- Pour un scan plus discret, réduire `-T4` à `-T2`.

Vérifications côté détection :
- Suricata : `docker exec -it suricata tail -n 200 /var/log/suricata/eve.json | grep -i scan`
- Wazuh : `docker exec -it wazuh-manager tail -n 200 /var/ossec/logs/alerts/alerts.log`
- Grafana : prendre une capture d'écran du dashboard montrant les événements autour du timestamp du scan

2) Brute-force SSH — Hydra
- Objectif : déclencher la détection brute-force et tester la réponse active Wazuh
- Pré-requis : wordlist (ex : `rockyou.txt`) sur la machine d'attaque
- Exemple (cible : port exposé 2222 du conteneur `ssh-test`) :

```bash
TARGET=<IP_DE_L_HOTE_DOCKER>
hydra -s 2222 -l root -P /path/to/rockyou.txt -t 4 ssh://$TARGET
```

Observations attendues :
- Alerte Wazuh (règle de brute-force) niveau 10
- Si réponse active configurée : IP bloquée via iptables (vérifier `iptables -L` dans l'indexeur/blocker)

Notes et procédure détaillée :
- Placer la sortie de Hydra dans un fichier pour capture de preuve :

```bash
hydra -s 2222 -l root -P /path/to/rockyou.txt -t 4 ssh://$TARGET | tee results/hydra_root_2222.log
```

- Vérifier côté Wazuh après le test :
  - `docker exec -it wazuh-manager tail -n 200 /var/ossec/logs/alerts/alerts.log | grep -i "brute"`
  - Capturer la ligne d'alerte et le timestamp, exporter en PNG depuis le dashboard Wazuh
- Si le projet utilise un bloqueur (iptables/ufw), vérifier l'entrée bloquante :
  - `docker exec -it <blocker_container> iptables -L -n | grep <IP_ATTAQUANTE>`

3) Injection SQL (DVWA) — détection Suricata + création de cas TheHive
- Objectif : provoquer et capturer une signature SQLi
- DVWA est exposé sur le port 8080 (cf `docker-compose.yml`)
- Exemple de payload simple (manuellement via navigateur) :

Payload d'authentification :
- `username` : `admin`
- `password` : `' OR '1'='1`

Exemple d'URL/payload UNION (selon param vulnérable) :

```
' UNION SELECT NULL--
```

Vérifications et collecte de preuve :
- Suricata : `docker exec -it suricata tail -n 200 /var/log/suricata/eve.json | grep -i sql`
- Exporter l'entrée JSON (EVE) correspondante : copier les objets `alert` et `http` dans `results/suricata_sqli_alert.json`
- TheHive (manuel ou API) : créer un cas avec `severity: HIGH`, `tlp: AMBER` et joindre les observables (IP source, URL, payload, extrait EVE JSON)

Exemple d'appel API TheHive (si API activée) :

```bash
curl -X POST -H "Content-Type: application/json" -u "thehive@local:password" \
  http://<THEHIVE_HOST>:9000/api/case -d '{"title":"SQLi DVWA","description":"Détection Suricata - SQLi","severity":3}'
```

- Joindre les observables via l'API ou l'interface web

4) Conseils pour la documentation et captures
- Capture d'écran Wazuh Dashboard montrant la règle déclenchée et le timestamp
- Extrait EVE JSON de Suricata (copier la ou les entrées alert)
- Capture TheHive montrant le cas et les tâches PICERL

Checklist de preuves (à inclure dans le rapport) :
- Capture Wazuh (PNG) avec URL et timestamp
- Fichiers `results/nmap_scan.nmap` et `results/nmap_scan.gnmap`
- Fichier `results/hydra_root_2222.log`
- Extrait `results/suricata_sqli_alert.json` (EVE JSON)
- Capture TheHive (PNG) et ID du cas

5) Commandes d'audit utiles
- Lister réseaux Docker : `docker network ls`
- Inspecter connectivité : `docker network inspect soc-backend`
- Tester résolution DNS entre conteneurs : `docker exec -it <container> nslookup grafana`

Ajouts pratiques :
- Exporter logs compressés :

```bash
mkdir -p results/logs && docker exec -it suricata sh -c "tail -n 1000 /var/log/suricata/eve.json" > results/logs/suricata_eve_tail.json
tar -czf results/logs.tar.gz results/logs
```

6) Remarques de sécurité
- N'exposez pas `rockyou.txt` ou autres wordlists sur des réseaux publics
- Après les tests, réinitialisez/supprimez les conteneurs compromis et conservez les logs pour le rapport

---
Fichiers d'accompagnement : `scripts/nmap_scan.sh`, `scripts/hydra_bruteforce.sh`, `scripts/sqli_demo.sh` (exécutables)

---
TODO rapide pour la soumission :
- Vérifier que le dossier `results/` contient toutes les preuves listées
- Ajouter un court README dans `rapport/` décrivant les fichiers joints
