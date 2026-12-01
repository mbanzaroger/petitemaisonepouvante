# Pipeline CI/CD DevSecOps (GitHub Actions)

Le pipeline est implémenté dans `.github/workflows/` (4 workflows). Ce document décrit le flux, les outils et les indicateurs qu'ils alimentent. La gouvernance du dépôt (branches, versions, environnements) est décrite dans `10-gouvernance-depot.md`.

## Vue d'ensemble

```mermaid
flowchart LR
    DEV["Commit / Pull Request"] --> CI
    subgraph CI["ci.yml — à chaque PR et push sur develop / main"]
        direction TB
        C0["Titre de PR<br/>Conventional Commits"]
        C1["actionlint<br/>workflows"]
        C2["gitleaks<br/>secrets"]
        C3["Trivy fs<br/>SCA bloquant + IaC"]
        C4["Dependency Review<br/>PR"]
        C5["Maven verify<br/>unitaires, Testcontainers, Cucumber<br/>JaCoCo ≥ 80 %"]
        C6["SonarQube Cloud (sonar.yml)<br/>1 projet : 5 services + site<br/>Quality Gate bloquant"]
        C7["Build image<br/>tag = sha"]
        C8["Trivy image<br/>bloquant"]
        C9["SBOM SPDX"]
        C10["Push GHCR<br/>(push uniquement)"]
        F1["Front-end : ESLint jsx-a11y,<br/>TypeScript, Vitest ≥ 80 %, build"]
        F2["Image web-frontend<br/>lecture seule, en-têtes, Trivy, SBOM"]
        C2 --> C5 --> C6
        C2 --> F1 --> F2
        F1 --> C6
        C3 --> C7
        C5 --> C7 --> C8 --> C9 --> C10
        OK{{"Résultat CI<br/>check exigé"}}
    end
    DEV --> Q["codeql.yml<br/>SAST Java + workflows"]
    CI -->|"push vert sur develop / main<br/>(workflow réutilisable)"| CD
    subgraph CD["cd.yml — staging éphémère"]
        direction TB
        D1["Cluster kind"] --> D2["Images du commit<br/>chargées"] --> D3["Socle : Envoy Gateway, cert-manager,<br/>Keycloak, RabbitMQ"] --> D4["kubectl apply -k<br/>overlay staging"] --> D5["Smoke tests"] --> D7["Acceptation<br/>Cucumber"] --> D9["Site : e2e Playwright<br/>+ accessibilité axe"] --> D8["Supervision US5<br/>métriques, alertes, logs"] --> D6["DAST OWASP ZAP<br/>API et site"]
    end
    REL["Release publiée<br/>tag vX.Y.Z sur main"] --> R
    subgraph R["release.yml"]
        direction TB
        R1["Images versionnées<br/>provenance + SBOM"] --> R2["Trivy image"] --> R3["SBOM et docs<br/>joints à la release"]
        R3 --> R4{"Approbation<br/>environnement production"} --> R5["Déploiement production"]
        R0["Indicateur 2 : analyse de main<br/>pour ce commit, Quality Gate vert"] --> R4
    end
```

Le déploiement en staging est un **workflow réutilisable** (`on: workflow_call`) appelé par le job `CD staging` de `ci.yml` une fois le check « Résultat CI » vert, uniquement sur un push vers `develop` ou `main`. Il déploie donc toujours le commit qui vient d'être validé (`github.sha`). Un déclencheur `workflow_run` avait été utilisé au départ : CodeQL l'a signalé (2 alertes élevées « Cache Poisoning via execution of untrusted code »), car le SHA déployé provenait d'un autre workflow et le code s'exécutait dans le contexte privilégié de la branche par défaut. Le lancement manuel (`workflow_dispatch`) reste possible sur une branche pour valider un changement d'infrastructure avant fusion.

**Image construite à partir du jar testé** (20/11/2026) : le job « Build et tests » publie le jar qu'il vient de tester, et le job « Image » le substitue à l'étape Maven du Dockerfile (`build-contexts: build=…`). L'image embarque donc exactement le code testé, et sa construction ne télécharge plus rien. Maven Central refusait certains runners pendant `docker build` (sept relances manuelles les 19 et 20/11/2026). En release, le jar est compilé sur le runner, avec le dépôt Maven en cache. En local, `docker compose` garde la compilation Maven dans le Dockerfile.

**Analyse SonarQube Cloud** (`sonar.yml`, 01/12/2026) : le scanner CLI (version figée, signature GPG vérifiée par l'action officielle) analyse les sources du commit et les artefacts de la CI : classes compilées et dépendances extraites du jar testé, classes de test et rapport JaCoCo des services, `lcov.info` de Vitest pour le site. Il n'y a donc aucun build dans l'analyse, et les mêmes entrées servent dans les deux cas suivants :
- **PR ouvertes par une personne et pushes** : `ci.yml` appelle `sonar.yml` (job `sonar`, inclus dans « Résultat CI »).
- **PR de Dependabot** : GitHub ne donne pas les secrets Actions à leurs runs, et le projet ne crée pas de secret Dependabot. `sonar.yml` se déclenche alors en `workflow_run` après leur CI, dans le contexte du dépôt, seulement pour une branche `dependabot/` de ce dépôt (pas de fork). Il n'exécute aucun code de la PR : pas de build, pas de cache, fichiers de configuration Sonar de la PR supprimés, tous les paramètres venant du workflow lu sur la branche par défaut. Le jeton n'est remis qu'au scanner.

Dans les deux cas, le résultat est publié en statut de commit **« Indicateur 2 — SonarQube »** (check exigé sur `develop` et `main`). Sur une PR et sur `develop`, le Quality Gate porte sur le code modifié ; sur `main`, le workflow vérifie aussi les seuils de l'indicateur 2 sur tout le code (dette ≤ 5 %, duplication ≤ 3 %). Avant la production, `release.yml` refuse une version si l'analyse de `main` pour son commit manque, si le Quality Gate n'est pas vert ou si un seuil est dépassé.

**Un seul projet SonarQube** pour tout le dépôt (`mbanzaroger_petitemaisonepouvante`, branche principale `main`, mise en place décrite dans `docs/10`) : une seule analyse couvre les 5 services et le site, avec un seul Quality Gate et un seul résultat. L'analyse automatique de SonarQube Cloud est désactivée, seule l'analyse par la CI est utilisée. Deux classes techniques identiques dans chaque service (filtre de corrélation, conversion des rôles Keycloak) sont exclues du calcul de la duplication : duplication assumée entre microservices, sans bibliothèque partagée (ADR-001), dette suivie dans `docs/04`. `main` est la branche principale dans SonarQube Cloud et la seule mesurée sur tout son code (seuils de l'indicateur 2 et porte de la release) ; `develop` et les PR sont mesurées sur leurs changements par rapport à `main`. En cas d'échec, le résumé du job liste les conditions non tenues du Quality Gate.

**Lanceur Maven** (`scripts/mvn.sh`, 20/11/2026) : la CI, la CD (Cucumber) et la release lancent Maven par ce script. Il utilise le Maven Wrapper du module (version figée) ; si la distribution du wrapper ne se télécharge pas après deux essais (« wget: Failed to fetch », CD du 20/11/2026), il se replie sur le Maven du runner et l'écrit en avertissement dans le résumé du workflow.

**Garde-fou de traçabilité** : après le déploiement, le CD vérifie que chaque service (et le site `web-frontend`, depuis le 16/11/2026) tourne avec l'image `sha-<commit>` et échoue sinon. Il a été ajouté le 15/11/2026 après la découverte, pendant l'US5, qu'une surcharge Kustomize (`kustomize edit set image <service>=…`) ne visait plus le nom d'image produit par la base : le staging déployait silencieusement l'image `:develop` au lieu de celle du commit testé. Les métriques métier de l'US5, absentes du staging, ont révélé l'écart.

## Étape → outil → indicateur alimenté

| Étape | Outil | Workflow / job | Bloquant | Indicateur alimenté (`04-indicateurs-qualite.md`) |
|---|---|---|---|---|
| Conventions | Contrôle du titre de PR | `ci.yml` / `pr-title` | Oui | Maintenabilité (historique lisible, changelog) |
| Intégrité du pipeline | actionlint, CodeQL `actions` | `ci.yml` / `lint`, `codeql.yml` | Oui | 4 — vulnérabilités (chaîne d'approvisionnement) |
| Secrets | gitleaks | `ci.yml` / `secrets` | Oui | 4 — vulnérabilités critiques = 0 |
| SCA | Trivy fs (dépendances Maven) | `ci.yml` / `sca` | Oui (critique, haute) | 4 — vulnérabilités critiques/hautes = 0 |
| IaC | Trivy config (Dockerfile, Kubernetes) | `ci.yml` / `sca` | Non (rapport dans Security) | 4 — mauvaise configuration |
| Revue des dépendances | Dependency Review | `ci.yml` / `dependency-review` | Oui (haute) | 4 |
| Tests unitaires | JUnit 5, Mockito | `ci.yml` / `build-test` | Oui | 1 — couverture ≥ 80 % (JaCoCo, contrôlée dans le job) |
| Tests d'intégration | Testcontainers (PostgreSQL, RabbitMQ réels) | `ci.yml` / `build-test` | Oui | 1 et fiabilité |
| Tests d'acceptation | Cucumber, Gherkin en français (US1 à US4, 401/403/404), contre le staging déployé | `cd.yml` | Oui | Adéquation fonctionnelle |
| Front-end : lint et types | ESLint (`jsx-a11y` strict, règles React), TypeScript strict | `ci.yml` / `frontend` | Oui | Maintenabilité, accessibilité |
| Front-end : tests | Vitest + Testing Library (composants rendus, API simulée), build sans code en ligne, budget de poids gzip (premier affichage ≤ 110 Ko, total ≤ 155 Ko) | `ci.yml` / `frontend` | Oui | 1 — couverture ≥ 80 % (lignes, `coverage-summary.json`) ; performance (3) côté navigateur |
| Image du site | Démarrage en lecture seule et contrôle des en-têtes, Trivy, SBOM | `ci.yml` / `frontend-image` | Oui | 4 |
| Tests de bout en bout | Playwright (Chromium) contre le site déployé : parcours confirmé et annulé, connexion Keycloak réelle, espace administrateur, refus selon le rôle, pages légales, en-têtes, absence de jeton dans le stockage | `cd.yml` | Oui | Adéquation fonctionnelle, sécurité |
| Accessibilité | axe-core (WCAG 2.2 A/AA, base du RGAA 4.1) sur 14 pages ou états, dont la page de connexion Keycloak, captures jointes au rapport | `cd.yml` (Playwright) | Oui (0 violation) | Utilisabilité (ISO 25010) |
| Qualité web | Lighthouse 13.6.0 (bureau) sur 3 pages, rapports HTML en artefact | `cd.yml` | Oui (seuils par catégorie) | Performance (3), utilisabilité |
| Règles d'alerte | `promtool check config` et `test rules` (`infra/monitoring/alerts.test.yml`) | `ci.yml` / `lint` | Oui | Fiabilité de la supervision |
| Analyse statique | SonarQube Cloud : un projet pour le dépôt (5 services et site), Quality Gate attendu, seuils vérifiés sur `main` | `sonar.yml` (appelé par `ci.yml` / `sonar` ; `workflow_run` pour les PR de Dependabot) | Oui | 2 — dette ≤ 5 %, duplication ≤ 3 % |
| Porte qualité de la version | Analyse SonarQube de `main` pour le commit de la release, Quality Gate et seuils de l'indicateur 2 | `release.yml` / `qualite` | Oui (avant la production) | 2 |
| SAST | CodeQL `java-kotlin` (security-extended) | `codeql.yml` | Alertes dans Security | 4 |
| Scan d'image | Trivy image | `ci.yml` / `image`, `release.yml` | Oui (critique, haute) | 4 |
| SBOM et provenance | Syft (SPDX), attestations BuildKit | `ci.yml` / `image`, `release.yml` | – | Intégrité logicielle (OWASP A08) |
| Déploiement | kind + Kustomize | `cd.yml` | Oui | Disponibilité (rollout réussi) |
| Smoke tests | `scripts/smoke-test.sh` | `cd.yml` | Oui | Disponibilité |
| Supervision | kube-prometheus-stack, `k8s/monitoring/verify.sh` (cibles, métriques, alertes chargées, Grafana, logs corrélés ; valeurs attendues tirées du dépôt) | `cd.yml` | Oui | US5 ; mesure du p95 (indicateur 3) |
| DAST | OWASP ZAP : baseline passif puis scan actif de l'API à partir du contrat OpenAPI, authentifié, et baseline du site (`scripts/dast.sh`) | `cd.yml` | Oui pour les règles qualifiées FAIL dans `.zap/rules.tsv` (API : injections, en-têtes) et `.zap/rules-site.tsv` (site : CSP, anti-clickjacking, Permissions-Policy) | 4 |
| Charge | JMeter (hors pipeline, démonstration en soutenance) | `load-tests/` | – | 3 — p95 < 300 ms, erreurs < 1 % |
| Production | Environnement `production` avec approbation | `release.yml` / `production` | Validation manuelle | – |

## Choix d'outillage (écarts par rapport au cadrage initial)
- **Trivy à la place d'OWASP Dependency-Check pour la SCA** : un seul outil couvre dépendances, images et IaC ; pas de clé NVD ; exécution en quelques secondes. Dependency-Check reste l'alternative évaluée dans l'expérimentation E2.
- **SonarQube Cloud** (offre gratuite des projets open source pour un dépôt public) plutôt qu'un serveur SonarQube auto-hébergé : pas d'infrastructure à maintenir, et l'historique nécessaire au Quality Gate « code nouveau » est conservé. Un seul projet pour le dépôt : `mbanzaroger_petitemaisonepouvante`. L'analyse n'est **jamais sautée** : sans le secret `SONAR_TOKEN`, le job échoue. Un serveur SonarQube Community Build facultatif (`docker compose --profile sonar`, script `scripts/sonar-local.sh`, port 9000) permet d'explorer les résultats en local ; il n'analyse que la branche principale, sans PR, et ne remplace pas la mesure de la CI.
- **CodeQL** ajouté : SAST natif GitHub, alertes centralisées dans l'onglet Security avec Trivy.
- **Playwright + axe-core** pour le front-end plutôt que Cypress : navigateurs réels pilotés sans proxy, intégration axe officielle, rapport HTML autonome avec captures. Les traces Playwright ne sont pas conservées en CI, car elles enregistrent les valeurs saisies (mots de passe éphémères du staging).
- **Actions épinglées par SHA de commit** : réponse directe à la compromission de `trivy-action` de mars 2026 (GHSA-69fq-xp46-6x23), où 76 tags de version ont été redirigés vers un code malveillant.

*Le déploiement en production n'est pas pénalisé s'il n'est pas implémenté (consignes) : le job `production` s'arrête après l'approbation tant qu'aucun cluster n'est configuré.*
