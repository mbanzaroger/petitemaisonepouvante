#!/usr/bin/env bash
# SonarQube Community Build local, optionnel : démarre le serveur (http://localhost:9000), crée le projet local,
# construit les 5 services et le site avec leur couverture, puis envoie l'analyse.
# La mesure de référence (indicateur 2) reste celle de SonarQube Cloud, faite par la CI : ce serveur sert à explorer
# les résultats en local. Dans un Codespace, ouvrir l'onglet « Ports » : le port 9000 apparaît une fois le serveur démarré.
#   scripts/sonar-local.sh                construit avec les tests (couverture), puis analyse
#   scripts/sonar-local.sh --sans-tests   ni tests ni couverture (plus rapide)
#   scripts/sonar-local.sh --arret        arrête le serveur (données conservées dans les volumes Docker)
# Connexion : admin, mot de passe SONARQUBE_ADMIN_PASSWORD (infra/.env, généré au premier lancement).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
RACINE=$PWD

URL=http://localhost:9000
CLE=petitemaisonepouvante-local
NOM="La Petite Maison de l'Épouvante (local)"
SCANNER=sonarsource/sonar-scanner-cli:12.4.0.4321_8.4.0 # version du scanner figée ; Dependabot ne suit pas cette ligne
TESTS=1

dc() { docker compose -f infra/docker-compose.yml --profile sonar "$@"; }

case "${1:-}" in
  --sans-tests) TESTS=0 ;;
  --arret) dc stop sonarqube; exit 0 ;;
  "") ;;
  *) echo "Option inconnue : $1 (voir l'en-tête du script)"; exit 2 ;;
esac

for outil in docker curl jq unzip openssl; do
  command -v "$outil" >/dev/null || { echo "Outil manquant : $outil"; exit 1; }
done

# --- Mot de passe de l'administrateur (jamais versionné : infra/.env est dans .gitignore) ---
[ -f infra/.env ] || infra/init-env.sh
if ! grep -q '^SONARQUBE_ADMIN_PASSWORD=' infra/.env; then
  # Suffixe pour satisfaire la politique de mot de passe de SonarQube (majuscule, minuscule, chiffre, symbole)
  echo "SONARQUBE_ADMIN_PASSWORD=$(openssl rand -hex 16)Aa-1" >> infra/.env
fi
MDP=$(grep '^SONARQUBE_ADMIN_PASSWORD=' infra/.env | cut -d= -f2-)

# --- Serveur ---
echo "== SonarQube : démarrage (1 à 3 minutes au premier lancement)"
dc up -d sonarqube
statut() { curl -fsS "$URL/api/system/status" 2>/dev/null | jq -r '.status // empty' || true; }
for _ in $(seq 1 90); do
  [ "$(statut)" = UP ] && break
  sleep 5
done
if [ "$(statut)" != UP ]; then
  echo "SonarQube ne répond pas après 7 minutes. Journal : docker compose -f infra/docker-compose.yml --profile sonar logs sonarqube"
  exit 1
fi

# --- Appels authentifiés : le mot de passe passe par l'entrée standard de curl, jamais dans la ligne de commande ---
# Usage : api MOT_DE_PASSE [options curl] URL
api() {
  local mdp=$1; shift
  mdp=${mdp//\\/\\\\}; mdp=${mdp//\"/\\\"} # le fichier de configuration de curl échappe \ et "
  curl -K - "$@" <<<"user = \"admin:$mdp\""
}

# --- Compte administrateur : le mot de passe initial « admin » est remplacé au premier lancement ---
admin_valide() { api "$1" -fsS "$URL/api/authentication/validate" | jq -e '.valid == true' >/dev/null 2>&1; }
if ! admin_valide "$MDP"; then
  api admin -fsS -X POST "$URL/api/users/change_password" \
    --data-urlencode login=admin --data-urlencode previousPassword=admin --data-urlencode "password=$MDP" >/dev/null \
    || { echo "Mot de passe de admin inconnu (ni SONARQUBE_ADMIN_PASSWORD de infra/.env, ni « admin »)."
         echo "Repartir de zéro : docker compose -f infra/docker-compose.yml --profile sonar down -v"; exit 1; }
fi

# --- Projet et jeton d'analyse (un jeton neuf à chaque lancement, jamais écrit sur le disque) ---
api "$MDP" -s -X POST "$URL/api/projects/create" \
  --data-urlencode "project=$CLE" --data-urlencode "name=$NOM" >/dev/null || true # déjà créé : sans importance
api "$MDP" -s -X POST "$URL/api/user_tokens/revoke" --data-urlencode name=analyse-locale >/dev/null || true
JETON=$(api "$MDP" -fsS -X POST "$URL/api/user_tokens/generate" --data-urlencode name=analyse-locale | jq -r '.token')
[ -n "$JETON" ] && [ "$JETON" != null ] || { echo "Jeton d'analyse non créé"; exit 1; }

# --- Construction : mêmes entrées que l'analyse de la CI (classes, dépendances, tests, couverture) ---
sources=""; tests=""; binaires=""; tbinaires=""; libs=""; jacoco=""
ajouter() { if [ -n "${!1}" ]; then printf -v "$1" '%s,%s' "${!1}" "$2"; else printf -v "$1" '%s' "$2"; fi; }
for service in catalog-service order-service stock-service community-service editorial-service; do
  racine="services/$service"
  echo "== $service : construction"
  if [ "$TESTS" = 1 ]; then
    (cd "$racine" && bash "$RACINE/scripts/mvn.sh" -B -ntp -q verify)
  else
    (cd "$racine" && bash "$RACINE/scripts/mvn.sh" -B -ntp -q -DskipTests package)
  fi
  jar=$(find "$racine/target" -maxdepth 1 -name '*.jar' ! -name '*.original' | head -n 1)
  [ -n "$jar" ] || { echo "jar absent pour $service"; exit 1; }
  # Le jar Spring Boot contient toutes les dépendances : elles servent de bibliothèques à l'analyse Java
  rm -rf "$racine/target/libs" "$racine/target/extrait" && mkdir -p "$racine/target/extrait"
  unzip -q "$jar" 'BOOT-INF/lib/*' -d "$racine/target/extrait"
  mv "$racine/target/extrait/BOOT-INF/lib" "$racine/target/libs" && rm -rf "$racine/target/extrait"
  ajouter sources "$racine/src/main/java"; ajouter tests "$racine/src/test/java"
  ajouter binaires "$racine/target/classes"; ajouter tbinaires "$racine/target/test-classes"
  ajouter libs "$racine/target/libs/*.jar"
  [ -f "$racine/target/site/jacoco/jacoco.xml" ] && ajouter jacoco "$racine/target/site/jacoco/jacoco.xml"
done
ajouter sources frontend/src; ajouter tests frontend/src
if [ "$TESTS" = 1 ]; then
  echo "== site : tests et couverture"
  (cd frontend && npm ci --ignore-scripts --no-audit --no-fund && npm run test:coverage)
  # Les chemins du lcov sont relatifs à frontend/ ; l'analyse part de la racine du dépôt (idempotent)
  sed -i 's#^SF:src/#SF:frontend/src/#' frontend/coverage/lcov.info
fi

# --- Analyse (scanner officiel dans Docker, même configuration que la CI) ---
args=(
  "-Dsonar.projectKey=$CLE" "-Dsonar.projectName=$NOM" "-Dsonar.host.url=$URL"
  "-Dsonar.sourceEncoding=UTF-8" "-Dsonar.scm.disabled=true"
  "-Dsonar.sources=$sources" "-Dsonar.tests=$tests"
  "-Dsonar.exclusions=frontend/src/test/**,frontend/src/**/*.test.ts,frontend/src/**/*.test.tsx"
  "-Dsonar.test.inclusions=services/*/src/test/java/**,frontend/src/test/**,frontend/src/**/*.test.ts,frontend/src/**/*.test.tsx"
  "-Dsonar.coverage.exclusions=**/*Application.java,frontend/src/main.tsx,frontend/src/vite-env.d.ts"
  # Duplication assumée entre microservices (ADR-001), comme dans sonar.yml
  "-Dsonar.cpd.exclusions=services/*/src/main/java/**/CorrelationIdFilter.java,services/*/src/main/java/**/KeycloakRealmRoleConverter.java"
  "-Dsonar.java.source=21" "-Dsonar.java.binaries=$binaires" "-Dsonar.java.libraries=$libs"
  "-Dsonar.java.test.binaries=$tbinaires" "-Dsonar.java.test.libraries=$libs"
)
[ -n "$jacoco" ] && args+=("-Dsonar.coverage.jacoco.xmlReportPaths=$jacoco")
[ -f frontend/coverage/lcov.info ] && args+=("-Dsonar.javascript.lcov.reportPaths=frontend/coverage/lcov.info")
echo "== Analyse"
docker run --rm --network host -u "$(id -u):$(id -g)" \
  -e SONAR_TOKEN="$JETON" -e SONAR_USER_HOME=/tmp/.sonar \
  -v "$RACINE:/usr/src" "$SCANNER" "${args[@]}"

echo
echo "Résultat : $URL/dashboard?id=$CLE (admin / SONARQUBE_ADMIN_PASSWORD dans infra/.env)"
if [ -n "${CODESPACE_NAME:-}" ]; then
  echo "Dans le Codespace : https://${CODESPACE_NAME}-9000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}/dashboard?id=$CLE"
fi
