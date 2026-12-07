# Soutenance — trame, notes et préparation des questions

> **Date** : vendredi 26/02/2027 · **Format** : 20 minutes de présentation, 15 minutes d'échange · **Public** : jury de spécialistes.
> **Support** : présentation « La Petite Maison de l’Épouvante — V1 : processus, POC et sécurité » (25 diapositives dont 2 d'annexe, notes de l’orateur incluses, export PDF et PowerPoint depuis l’outil de présentation) ; ce document en est la trame versionnée. **Démonstration** : `docs/demo/script-demo.md`.
> **Structure** : elle suit le sommaire demandé par l'évaluation : 01 POC, 02 architecture, 03 technologies, 04 métriques qualité, 05 cycle DevSecOps et CI/CD, 06 tests, 07 livrables, 08 budgets, 09 RACI, 10 matrice de risques.

## 1. Trame minutée (20 min)

| # | Partie | Diapositive | Durée | Cumul | Message à faire passer |
|---|---|---|---|---|---|
| 1 | — | Titre | 0:30 | 0:30 | Lead Developer de la V1 ; chaque exigence est démontrée par une mesure, pas par une déclaration |
| 2 | — | Sommaire | 0:20 | 0:50 | Dix parties dans l'ordre demandé ; repères de temps |
| 3 | 01 POC | La mission du POC | 1:15 | 2:05 | Exigences du sujet → réponse du POC ; la commande avec réservation de stock porte le chiffre d'affaires |
| 4 | 01 POC | La saga de commande | 0:50 | 2:55 | Boîte d'envoi, idempotence, file de rebut : ni perte ni double traitement |
| 5 | 01 POC | Démonstration | 3:45 | 6:40 | Parcours de commande **dans le site**, refus 401/403/404, Grafana pendant le test de charge |
| 6 | 02 Architecture | Vue d'ensemble | 1:15 | 7:55 | Gateway API, 5 services, une base chacun, saga sur RabbitMQ, JWT vérifié deux fois, réseau fermé par défaut |
| 7 | 02 Architecture | Sécurité par zone | 0:50 | 8:45 | Chaque zone a une mesure vérifiée automatiquement ; trois écarts connus, inscrits au plan de remédiation |
| 8 | 03 Technologies | La pile | 0:35 | 9:20 | Pile cohérente et à jour, versions précises |
| 9 | 03 Technologies | Expériences E1 à E4 | 0:35 | 9:55 | Chaque technologie phare adoptée **sur preuve** ; Ingress NGINX, Kafka, ELK écartés |
| 10 | 04 Métriques | Quatre indicateurs ISO 25010 | 0:40 | 10:35 | Mesurés, datés et **bloquants** : couverture 95,0 %, dette 0,0 %, duplication 1,9 %, p95 7 ms, 0 vulnérabilité corrigeable |
| 11 | 04 Métriques | La dette bloquée à la source | 0:30 | 11:05 | Quality Gate à chaque PR et push ; E2 cas 5 : PR bloquée à 43,5 % de duplication |
| 12 | 05 DevSecOps | Cycle en huit étapes | 0:50 | 11:55 | Sécurité à chaque étape, avec une preuve ; STRIDE dès le plan ; délais par sévérité |
| 13 | 05 CI/CD | Chaîne CI/CD | 1:00 | 12:55 | CI → staging éphémère vérifié à chaque fusion → release sous approbation |
| 14 | 06 Tests | Pyramide de tests | 0:45 | 13:40 | 371 tests automatisés ; tout bug corrigé reçoit un test de non-régression |
| 15 | 06 Tests | Tests de charge | 0:45 | 14:25 | Nominal 63 req/s, p95 7 ms, 0 % d'erreurs ; stress 1 904 req/s, catalogue de 1 à 3 instances |
| 16 | 07 Livrables | Trois parties, quatorze versions | 0:30 | 14:55 | Processus, réalisation, remédiation ; 14 versions, 52 issues |
| 17 | 08 Budgets | Charges en jours-homme | 0:30 | 15:25 | 28,5 jours-homme de remédiation en 14 actions ; formation ciblée ; équipe cible de 6 |
| 18 | 09 RACI | Répartition des rôles | 0:25 | 15:50 | Proposition à valider ; un seul A par ligne ; le Lead Dev porte seul plusieurs rôles aujourd'hui (risque repris) |
| 19 | 10 Risques | Analyse de sécurité | 0:55 | 16:45 | 10 sources, 29 constats, sévérité réévaluée dans le contexte ; audit du 01/12 : 54 contrôles, 67 % puis 73 % |
| 20 | 10 Risques | Matrice de risques | 1:00 | 17:45 | Un seul risque critique (V-17, client de test Keycloak), bloquant pour la production |
| 21 | 10 Risques | Plan de remédiation | 0:50 | 18:35 | 14 actions, 28,5 jours ; P1 (9 j) avant la production ; gel des changements le 22/02/2027 |
| 22 | — | Bilan | 1:00 | 19:35 | Tenu, détecté par la chaîne, à refaire, à venir |
| 23 | — | Questions | — | — | 15 minutes d'échange ; réponses du §3 |
| 24 | Annexe | Accessibilité RGAA | — | — | À ouvrir si le jury interroge l'accessibilité |
| 25 | Annexe | Retours d'expérience | — | — | À ouvrir pour ce que la chaîne a détecté ou évité |

Total : **19:35**, soit 25 secondes de marge ; les répétitions chronométrées (#41) valident ce minutage. Repères de temps : démonstration terminée à **6:45** au plus tard, chaîne CI/CD à **13:00**, tests de charge à **14:30**. En retard, raccourcir la démonstration au parcours de commande et à Grafana, et montrer le dernier run du test de charge au lieu de le lancer ; la diapositive 18 (RACI) peut tenir en 15 secondes.

## 2. Notes par diapositive

Les notes complètes de l'orateur sont dans la présentation ; ce sont ici les points à ne pas oublier.

1. **Titre** — Se présenter comme Lead Developer de la V1 ; annoncer le plan en une phrase.
2. **Sommaire** — Les parties 01 à 06 montrent comment le projet est conduit et prouvé ; les parties 07 à 10 montrent le pilotage.
3. **Mission du POC** — Reprendre les exigences du sujet : vente en ligne et diffusion, sécurité « contrainte forte », hébergement en Europe, équipe IT réduite. Le POC réalise la commande avec réservation de stock et la protège de bout en bout. L'audit du 01/12/2026 confirme que les exigences minimales sont couvertes. Les fonctions ajoutées (communauté, éditorial) ont chacune leur ADR (004 à 006).
4. **Saga** — Commande PENDING écrite avec son événement dans la même transaction ; publication confirmée par le broker ; réservation tout ou rien avec verrous ordonnés ; transition PENDING → final conditionnelle, donc idempotente ; message illisible en file de rebut. Preuves : E3 (200 événements uniques malgré 21 doublons, 4 000 messages sur 4 000 après panne d'un nœud). Limite à citer : relève de la boîte d'envoi toutes les 500 ms (R-11).
5. **Démonstration** — Suivre `docs/demo/script-demo.md`. Dans le site : panier conservé pendant la connexion, statut « En attente » puis « Confirmée » sans recharger, seconde commande annulée faute de stock ; en-têtes et stockage dans les outils de développement. Bruno pour les refus (401, 403, 404). Garder Grafana visible pendant le test de charge. Plan B : vidéo de secours (#41).
6. **Architecture** — Gateway API sur Envoy Gateway (ADR-003 : Ingress NGINX retiré en mars 2026) ; TLS par cert-manager ; JWT vérifié au Gateway **et** dans chaque service ; une base par service (ADR-001) ; NetworkPolicies en refus par défaut ; le site est servi par le même Gateway, sur la même origine que l'API ; hébergement en Europe (ADR-006).
7. **Sécurité par zone** — Edge (E1 : 401, 403, 200, TLS 1.3, renouvellement du certificat), site (aucun jeton dans le stockage, CSP sans script en ligne), applicatif (défense en profondeur), chaîne de livraison (actions épinglées par SHA). Transparence : trois écarts connus (mTLS, coffre de secrets, signature des images) à traiter avant la production.
8. **Pile** — Java 21, Spring Boot 4.1.2, PostgreSQL 16, Keycloak 26.8, Envoy Gateway 1.10. Ne pas lire la grille : retenir trois points (cohérence, preuve par l'expérience, chaîne automatisée).
9. **Expériences** — E1 Gateway + cert-manager + Keycloak (7/7) ; E2 pipeline qualité (4 dégradations bloquées sur 4) ; E3 RabbitMQ (0 perte, 0 double traitement, panne de nœud) ; E4 observabilité (alerte en 91 s sur panne réelle). Montrer qu'on a aussi **écarté** : Ingress NGINX, Kafka, ELK, Dependency-Check, distroless Debian 12.
10. **Indicateurs** — Couverture ≥ 80 % (95,0 % mesurés par SonarQube Cloud le 01/12/2026) ; dette ≤ 5 % (0,0 %) et duplication ≤ 3 % (1,9 %) ; p95 < 300 ms et erreurs < 1 % (7 ms, 0 %) ; 0 vulnérabilité critique ou haute corrigeable (les 8 hautes d'expat et d'util-linux : exception datée). Seuils **sur le code nouveau** et **bloquants**.
11. **Dette** — Quality Gate à chaque PR et push ; revérifié sur `main` avant la release. La seule dette assumée : deux classes techniques dupliquées dans les cinq services (environ 300 lignes), exclues de la détection et rattachées à l'ADR-001.
12. **DevSecOps** — 8 étapes (Plan → Monitor), chacune avec un outil et une preuve : STRIDE, revue et gitleaks, SAST CodeQL, SCA et scan d'image Trivy, SBOM, DAST ZAP, alertes. Politique : délais par sévérité (48 h, 7 j, 30 j, 90 j), exceptions datées.
13. **CI/CD** — CI à chaque PR (check unique « Résultat CI ») ; CD à chaque fusion sur un cluster éphémère (smoke tests, Cucumber, Playwright + axe, Lighthouse, supervision, ZAP) avec garde-fou sur l'image du commit ; release avec provenance, SBOM, Quality Gate sur `main` et approbation « production ». Actions épinglées par SHA (compromission de trivy-action, mars 2026). Limite : démarrage du cluster kind parfois instable (relance du job).
14. **Pyramide** — 173 méthodes Java, 161 tests Vitest, 16 scénarios Cucumber, 21 tests Playwright = 371 tests ; axe sur 14 pages et états, 0 violation. Audit RGAA manuel encore à faire (R-13) : axe ne couvre qu'environ 30 % des critères.
15. **Charge** — Distinguer le palier nominal (bloquant) du stress (observé). Limite assumée avant qu'on ne la pose : générateur et cluster sur la même machine de 4 vCPU. Constat né du test : le catalogue n'a pas de plafond de débit (V-11, R-01).
16. **Livrables** — 14 documents de référence et 7 ADR ; code, chaîne, expériences, démonstration ; analyse de sécurité, test de charge, plan de remédiation, audit du 01/12 ; 14 versions et 52 issues ; jalons J3 et J4 livrés avec plus de dix semaines d'avance.
17. **Budgets** — Le dépôt chiffre en jours-homme, pas en euros (taux journalier et hébergement hors sujet). Remédiation : P1 9 j, P2 13,5 j, P3 6 j. Formation : DevSecOps des juniors, 2 jours puis 4 semaines de binômage, évalués (Kirkpatrick). Marge de 2,5 semaines (environ 17 %).
18. **RACI** — Proposition à valider avec la direction ; un seul A par ligne ; deux juniors back-end réalisateurs ; référent sécurité consulté sur l'authentification et le réseau.
19. **Analyse de sécurité** — 30 entrées V-01 à V-30, dont V-29 faux positif exclu : 29 constats ; 13 corrigés ou évités, 5 exceptions ou risques acceptés, 11 à traiter. Expliquer la sévérité retenue sur un exemple : les 8 hautes d'expat et d'util-linux, sans correctif et non atteignables par la JVM.
20. **Matrice** — Probabilité en lignes, impact en colonnes. Seul risque critique : V-17 (client de test pme-tests), réponse R-02, bloquante pour la production. Élevé : V-11. Le placement des risques de projet dans la grille est mon appréciation, à confirmer en revue de risques.
21. **Remédiation** — Lire par priorité : P1 (Keycloak de production, coffre de secrets, audit RGAA, plus mTLS requis avant la production) ; chaque action a un coût, une échéance, une vérification et une issue GitHub.
22. **Bilan** — Tenu : quatre indicateurs mesurés, 73 % des 54 contrôles. Détecté par la chaîne : 4 défauts (alertes CodeQL, scans Trivy) et le staging qui ne déployait pas l'image testée. À refaire : activer SonarQube Cloud dès le premier jour ; séparer le générateur de charge. À venir : P1.
23. **Questions** — Réponses courtes du §3 ; ouvrir une annexe si la question porte sur l'accessibilité ou sur ce qui s'est mal passé.

### RACI proposé (diapositive 18)

Proposition pour l'équipe cible de six personnes, à valider avec la direction ; le sujet ne l'impose pas. R réalise · A approuve, un seul par ligne · C consulté · I informé.

| Activité | Lead Dev | Back-end ×2 | Front | DevOps | Sécurité | Direction |
|---|---|---|---|---|---|---|
| Architecture et ADR | A/R | C | C | C | C | I |
| Développement des services | A | R | C | I | C | I |
| Site et accessibilité | A | I | R | I | C | I |
| Pipeline CI/CD | A | C | C | R | C | I |
| Tests et qualité | A | R | R | C | I | I |
| Sécurité et remédiation | A | C | C | R | R | I |
| Mise en production | R | I | I | R | C | A |
| Budget et planning | R | I | I | I | I | A |

Aujourd'hui, le Lead Developer porte seul plusieurs de ces rôles : c'est un risque repris dans la matrice de risques.

## 3. Questions probables et éléments de réponse

| Question | Réponse courte | Où le montrer |
|---|---|---|
| Pourquoi des microservices pour une PME ? | Domaines aux charges différentes (catalogue public très lu, commande transactionnelle) ; mise à l'échelle indépendante prouvée par le HPA ; coût de complexité accepté et encadré (ADR-001) | `docs/adr/ADR-001`, `docs/14` |
| Pourquoi une saga chorégraphiée et pas une transaction distribuée ? | Pas de 2PC entre bases ; disponibilité de la commande même broker en panne (boîte d'envoi) ; idempotence prouvée par E3 et par les tests | `docs/03`, E3 |
| Pourquoi RabbitMQ plutôt que Kafka ? | Besoin de files de travail avec accusés, rebut et nouvelles tentatives, pas d'un journal rejouable ; opérateur Kubernetes mûr ; coût d'exploitation | E3, synthèse |
| Comment évitez-vous la dette technique ? | Indicateurs bloquants sur le code nouveau, revue de PR, Dependabot hebdomadaire, rapport de sécurité hebdomadaire, ADR ; mesurés par SonarQube Cloud le 01/12/2026 : dette 0,0 % et duplication 1,9 % | `docs/04`, `docs/10` |
| Que se passe-t-il si RabbitMQ tombe ? | Les commandes restent acceptées (202) et stockées dans la boîte d'envoi ; alerte `BoiteEnvoiBloquee` en 2 min ; publication au retour du broker | `docs/12` §5 |
| Pourquoi le JWT est-il vérifié deux fois ? | Défense en profondeur : un service joignable sans passer par le Gateway (erreur de NetworkPolicy) reste protégé | `docs/01` |
| Où sont stockés les jetons ? Pourquoi pas de BFF ? | En mémoire seulement (rien dans `localStorage`, vérifié par Playwright) ; jetons de 5 min ; CSP stricte contre l'injection. Un BFF à cookie ajoute un service, des sessions et du CSRF : utile pour des jetons longs, pas ici | ADR-002, `docs/13` §7 |
| Votre site est-il accessible ? | Conçu pour le RGAA (structure, focus, annonces, contrastes) ; axe à 0 violation sur 14 pages et états à chaque déploiement ; ces contrôles couvrent environ 30 % des critères, l'audit manuel est planifié avant la mise en ligne (R-13) | Rapport Playwright, `docs/11` |
| Pourquoi « non conforme » dans la déclaration ? | Sans audit, le RGAA interdit de se déclarer conforme, même partiellement ; les contrôles automatiques (axe, Lighthouse) sont verts mais ne couvrent qu'environ 30 % des critères. L'audit est planifié (R-13, #94) | Page « Accessibilité » du site, `docs/11` |
| Comment garantissez-vous l'hébergement en Europe ? | Production sur un Kubernetes managé européen (région France), bases managées chiffrées, sauvegardes dans une seconde région de l'UE, registre d'images et supervision dans le même périmètre ; la CI et le staging ne manipulent que des données fictives ; le site ne charge aucune ressource tierce | ADR-006 (décision 2), `docs/01` |
| Et les enchères, la vidéo, le festival en ligne ? | Conçus mais non développés : enchères avec verrou de ligne et prolongation anti-« sniping » (v2), vidéo HLS à segments signés réutilisant le contrôle d'accès du fanzine (v2), séances à jauge réservées comme du stock et jeton valable pendant la séance (v3) | ADR-006 (décision 3) |
| Comment passeriez-vous en production ? | Overlay de production, Keycloak en mode `start` avec PostgreSQL, coffre de secrets UE, mTLS, signature des images ; `release.yml` déploie après approbation | `docs/11` (P1), `release.yml` |
| Vos chiffres de charge sont-ils réalistes ? | Ordre de grandeur pessimiste : tout tourne sur 4 vCPU ; marge de 40 fois sur le seuil au nominal ; endurance et générateur séparé planifiés (R-12) | `docs/14` §4 |
| Pourquoi accepter 8 vulnérabilités hautes ? | Aucun correctif publié ; composants non atteignables par la JVM ; conteneur non root, lecture seule, sans shell ; réexamen hebdomadaire et livraison sous 7 j dès qu'un correctif sort | `docs/13` V-01 |
| Combien coûte le projet ? | Le dépôt chiffre en jours-homme, pas en euros : les montants dépendent du taux journalier et des tarifs d'hébergement, qui ne sont pas dans le sujet. Remédiation 28,5 jours-homme (P1 9, P2 13,5, P3 6) ; formation de 2 jours puis 4 semaines de binômage ; outillage gratuit ou open source ; euros = jours-homme × taux journalier | `docs/11`, `docs/09` |
| Pourquoi cette matrice RACI ? | C'est une proposition pour l'équipe cible de six personnes, à valider avec la direction : un seul A par ligne, le Lead Dev pour la technique, la direction pour la mise en production et le budget. Le Lead Dev porte seul plusieurs rôles aujourd'hui : c'est un risque repris dans la matrice | §2 de ce document (RACI), matrice de risques |
| Comment avez-vous piloté le projet ? | Jalons J0 à J5 avec rétroplanning, kanban, issues et PR systématiques, releases versionnées, audit à mi-parcours ; jalons J3 et J4 livrés avec plus de dix semaines d'avance | `docs/suivi-avancement.md`, `docs/audit/` |

## 4. Avant le jour J

- [x] Publier les releases jusqu'à v1.7.0 (14 versions, dernière le 01/12/2026).
- [x] Activer SonarQube Cloud (#32) : l'indicateur 2 est mesuré (01/12/2026).
- [ ] Traiter les déploiements « production » en attente d'approbation : rejeter ceux de v1.4.0, v1.4.1 et v1.5.0, supplantés par v1.7.0.
- [ ] Faire avancer le plan de remédiation (#73 à #83 et #94) : P2 au 15/12/2026, P3 au 13/02/2027 ; gel des changements à partir du 22/02/2027.
- [ ] Audit RGAA manuel (#94, R-13) ; à défaut, le présenter comme planifié (la déclaration reste honnêtement « non conforme »).
- [ ] Deux répétitions chronométrées (#41) avec le minutage du §1 (19:35), la seconde devant un tiers qui pose les questions du §3.
- [ ] Enregistrer la vidéo de secours de la démonstration complète (#41) et la garder hors ligne.
- [ ] La veille : lancer le CD staging avec la case « charge » pour disposer d'un run de référence récent.
- [ ] La veille : relire les chiffres de la présentation contre `docs/` (audit du 01/12 : 54 contrôles, 67 % puis 73 % ; 29 constats ; 14 actions, 28,5 jours-homme ; 371 tests).
