#!/bin/bash
set -e

REQUIRED=262144

if [ -r /proc/sys/vm/max_map_count ]; then
  CURRENT=$(cat /proc/sys/vm/max_map_count)
else
  echo "Impossible de lire /proc/sys/vm/max_map_count sur cette plateforme."
  exit 2
fi

echo "vm.max_map_count actuel: $CURRENT"

if [ "$CURRENT" -ge "$REQUIRED" ]; then
  echo "Valeur OK (>= $REQUIRED). Aucune action nécessaire."
  exit 0
fi

if grep -qi microsoft /proc/version 2>/dev/null; then
  echo "WSL détecté. Pour Docker Desktop/WSL, exécutez cette commande dans la distribution qui exécute Docker (ex: docker-desktop):"
  echo "  wsl -d docker-desktop sudo sysctl -w vm.max_map_count=$REQUIRED"
  echo "Ou ouvrez la distro concernée et exécutez : sudo sysctl -w vm.max_map_count=$REQUIRED"
fi

echo "Tentative de réglage temporaire (nécessite sudo)..."
if sudo sysctl -w vm.max_map_count=$REQUIRED; then
  echo "Réglage temporaire appliqué."
else
  echo "Échec du réglage temporaire. Vous aurez besoin d'appliquer la commande manuellement avec des privilèges root."
fi

echo "Rendre la valeur persistante en créant /etc/sysctl.d/99-wazuh.conf (nécessite sudo)..."
sudo bash -c "echo 'vm.max_map_count=$REQUIRED' > /etc/sysctl.d/99-wazuh.conf"

echo "Rechargement des paramètres sysctl..."
sudo sysctl --system || echo "Attention: sysctl --system a échoué; vérifiez /etc/sysctl.d/99-wazuh.conf"

echo "Valeur finale :"
cat /proc/sys/vm/max_map_count

echo "Si vous êtes sur Windows + Docker Desktop et que la valeur n'est pas appliquée, exécutez la commande dans la distribution WSL utilisée par Docker (souvent 'docker-desktop')."
