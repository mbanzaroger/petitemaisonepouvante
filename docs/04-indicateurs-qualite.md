# Indicateurs qualité (ISO 25010) et lutte contre la dette technique

| # | Indicateur | Caractéristique ISO 25010 | Seuil (Quality Gate) | Outil | Étape pipeline |
|---|---|---|---|---|---|
| 1 | Couverture de tests du code métier | Maintenabilité, fiabilité | ≥ 80 % | JaCoCo (services) et Vitest/V8 (site), contrôlés en CI, + SonarQube Cloud | Tests unitaires |
| 2 | Ratio de dette technique, duplication, complexité cognitive | Maintenabilité | dette ≤ 5 %, duplication ≤ 3 % | SonarQube Cloud (un projet pour le dépôt) | Analyse statique, porte avant la production |
| 3 | Latence p95 et taux d'erreur sous charge | Performance, fiabilité | p95 < 300 ms, erreurs < 1 % | JMeter + Prometheus | Test de charge |
| 4 | Vulnérabilités critiques/hautes non traitées | Sécurité | 0 | Trivy, CodeQL, ZAP | Scans |

## Mesures au 15/11/2026 (jalon J4)

| # | Mesure | Statut | Preuve |
|---|---|---|---|
| 1 | Couverture des lignes ≥ 80 % sur les 5 services, contrôlée à chaque build ; site web (01/12) : **96,3 %** des lignes, 88,5 % des branches (99,7 % le 16/11, avant la refonte de l'interface) | ✅ tenu | Jobs « Build et tests » et « Front-end », résumés « Indicateur 1 » |
| 2 | Mesuré depuis le 01/12/2026 : Quality Gate SonarQube Cloud **vert** sur `develop` pour les 6 composants (analyses séparées du 01/12) ; site web (code complet) : dette **0,0 %**, duplication **0,0 %**. Depuis le 01/12 (après-midi), un seul projet pour le dépôt : la dette et la duplication de l'ensemble sont mesurées à la première analyse de `main` (release suivante). Blocage démontré : cas 5 de E2 (duplication 43,5 %, PR #141) | ✅ tenu | `sonar.yml`, `release.yml` / `qualite`, PR #139 à #142 |
| 3 | Palier nominal : p95 **7 ms**, **0 %** d'erreurs (63 req/s) ; stress : p95 93 ms, 0 % à 1 904 req/s | ✅ tenu | `docs/14-test-de-charge.md` |
| 4 | **0** vulnérabilité critique ou haute corrigeable non traitée ; 8 hautes sans correctif du système de base sous exception datée | ✅ tenu | `docs/13-analyse-securite.md` |

**Mesure complémentaire (site web, 16/11/2026)** : accessibilité contrôlée par axe-core (WCAG 2.2 A/AA) sur les pages clés à chaque déploiement en staging, seuil **0 violation** (caractéristique « utilisabilité » d'ISO 25010). Ce contrôle automatisé ne remplace pas l'audit RGAA manuel prévu avant la mise en ligne (R-13). Depuis le 17/11/2026, Lighthouse complète l'indicateur 3 côté navigateur (performance ≥ 85 sur le catalogue, une fiche produit et le plan du site) et un budget de poids (≤ 110 Ko au premier affichage) bloque en CI un bundle qui gonflerait.

**Dette assumée (01/12/2026)** : le filtre de corrélation (`CorrelationIdFilter`) et la conversion des rôles Keycloak (`KeycloakRealmRoleConverter`) sont identiques dans les 5 services, environ 300 lignes au total. Chaque microservice se construit et se déploie seul, sans bibliothèque partagée (ADR-001) : ces deux classes sont donc exclues du calcul de la duplication de SonarQube (`sonar.cpd.exclusions`), et seulement elles. Si une troisième classe technique venait à être copiée, ou dès qu'un second développeur rejoint l'équipe, elles passeront dans un starter Spring commun publié sur GitHub Packages.

## Pourquoi ces indicateurs limitent la dette technique
- **Seuils bloquants** : un build qui dégrade un indicateur échoue ; la dette ne peut pas s'accumuler silencieusement.
- **Quality Gate sur le code nouveau** : le code ajouté doit respecter les seuils, même si l'historique est imparfait.
- **Tendance dans le temps** : Sonar et Grafana conservent l'historique ; une dérive est visible avant d'être coûteuse.
- **Dette de sécurité traitée comme une dette** : toute vulnérabilité critique/haute bloque la livraison ou fait l'objet d'une exception documentée et datée.
