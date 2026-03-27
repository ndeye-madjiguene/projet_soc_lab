# vm.max_map_count — explication et instructions

Contexte
--------
L'indexeur utilisé par Wazuh (Elasticsearch / OpenSearch selon l'image) exige que la valeur noyau `vm.max_map_count` soit au moins `262144`. Cette limite contrôle le nombre maximal de mappages mémoire qu'un processus peut créer; Elasticsearch utilise beaucoup de mappages mémoire pour ses indices et ses segments.

Pourquoi c'est nécessaire
------------------------
- Sans cette valeur, Elasticsearch peut échouer au démarrage avec une erreur indiquant que `max virtual memory areas vm.max_map_count [65530] is too low, increase to at least [262144]`.
- La valeur doit être définie sur l'hôte Linux (ou la VM Linux qui exécute Docker), pas à l'intérieur du conteneur.

Réglage temporaire (Linux)
---------------------------
Exécutez (nécessite privilèges root):

```bash
sudo sysctl -w vm.max_map_count=262144
```

Ceci prend effet immédiatement mais n'est pas persistant au redémarrage.

Rendre la valeur persistante (Linux)
------------------------------------
Créez un fichier de configuration sysctl et rechargez:

```bash
echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-wazuh.conf
sudo sysctl --system
```

Réglage pour WSL2 / Docker Desktop on Windows
---------------------------------------------
Sur Windows, Docker Desktop exécute des conteneurs dans une VM Linux (WSL2 ou la VM intégrée). Vous devez appliquer la valeur dans la distribution Linux qui exécute Docker:

- Si Docker Desktop utilise WSL2 (Par défaut sur les nouvelles versions): ouvrez la distribution WSL (ex: `wsl -d docker-desktop`) et exécutez dans cette distribution:

```bash
sudo sysctl -w vm.max_map_count=262144
# rendre persistant (si possible) :
echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-wazuh.conf
sudo sysctl --system
```

Remarque: certaines distributions Docker Desktop peuvent réinitialiser ces réglages après mise à jour; vérifiez avant la soutenance.

Alternative: usage de `sysctls` dans Docker Compose
---------------------------------------------------
Docker Compose permet de passer `sysctls` au niveau d'un service (Linux uniquement):

```yaml
services:
  wazuh-manager:
    sysctls:
      - vm.max_map_count=262144
```

Ceci transmet la valeur au conteneur mais **ne remplace pas** la nécessité d'appliquer la valeur dans le noyau hôte lorsque l'indexeur en a besoin; en pratique, définir la valeur sur l'hôte est la méthode fiable.

Vérification
------------
Vérifiez la valeur en local:

```bash
sysctl vm.max_map_count
# ou
cat /proc/sys/vm/max_map_count
```

Si vous voyez `262144`, la configuration est correcte.

Notes finales
-------------
Documentez dans votre rapport que vous avez réglé `vm.max_map_count=262144` et montrez la commande utilisée et la sortie `sysctl` pour preuve. Sans ce réglage la stack Wazuh/Elasticsearch risque de ne pas démarrer ou d'être instable.
