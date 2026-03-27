Rapport - soumission et contenu

Ce répertoire contient les documents et preuves pour la simulation d'attaque.

Fichiers importants :
- `attack_steps.md` : étapes détaillées de la simulation (Nmap, Hydra, SQLi).
- `results/` : dossier attendu contenant les preuves (captures, logs, exports Suricata, sorties Nmap, sorties Hydra).

Checklist pour la soumission finale :
1. Vérifier que `results/` contient :
   - `nmap_scan.nmap`, `nmap_scan.gnmap`
   - `hydra_root_2222.log`
   - `suricata_sqli_alert.json`
   - captures PNG du dashboard Wazuh et TheHive
2. Inclure `scripts/` (ex : `nmap_scan.sh`, `hydra_bruteforce.sh`, `sqli_demo.sh`) si exécutables
3. Ajouter ce README et `attack_steps.md` à la racine du package
4. Créer un archive ZIP nommé `projet_soc_lab_submission.zip` contenant : `rapport/`, `scripts/`, `results/` (ou seulement les preuves nécessaires)

Commande rapide pour créer l'archive (depuis la racine du projet sous Windows PowerShell) :

```powershell
Compress-Archive -Path rapport, scripts, results -DestinationPath projet_soc_lab_submission.zip -Force
```

Remarque : ne pas inclure de fichiers sensibles (wordlists publiques, clés privées).
