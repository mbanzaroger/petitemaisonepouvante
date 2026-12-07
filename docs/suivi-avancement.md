# Suivi d'avancement

Le suivi détaillé est tenu dans GitHub : [jalons](https://github.com/mbanzaroger/petitemaisonepouvante/milestones), [issues](https://github.com/mbanzaroger/petitemaisonepouvante/issues) et kanban (GitHub Projects). Ce tableau en donne la synthèse. Les numéros #9, #11 et #14 sont des pull requests Dependabot (mises à jour des images de `infra/`).

| Jalon | Version | Échéance | État | Issues |
|---|---|---|---|---|
| J0 — Cadrage | v0.1.0 | 10/10/2026 | ✅ Terminé | #1 à #3 |
| J1 — Processus qualité (phase 1) | v0.2.0 | 10/10/2026 | ✅ Terminé | #4 à #8, #10, #12 |
| Industrialisation CI/CD et audit | v0.3.0 | 14/11/2026 | ✅ Terminé | #13, #15, #16, #17 |
| J2 — Expérimentations (E1 à E4) + squelettes | v0.4.0 | 13/12/2026 | ✅ Terminé le 14/11/2026 | #18 à #24 |
| J3 — Développement du POC | v0.5.0 | 24/01/2027 | ✅ Terminé le 15/11/2026 | #25 à #31, #33 à #35 |
| J4 — Sécurité, charge, remédiation | v0.6.0 | 07/02/2027 | ✅ Terminé le 15/11/2026 | #36 à #39 |
| J5 — Soutenance | v1.0.0 | 25/02/2027 | 🟡 En cours : support livré (#40, mis à jour le 07/12/2026), répétitions et vidéo à faire (#41) | #40, #41 |
| Site web (ADR-002 révisé) | v1.1.0 | 16/11/2026 | ✅ Livré le 16/11/2026 | #92 |
| Site web v2 : administration, conformité, qualité web, observabilité | v1.2.0 | 17/11/2026 | ✅ Livré le 17/11/2026 | #100 |
| Espace communautaire : troc, dons, salons, modération | v1.3.0 | 18/11/2026 | ✅ Livré le 18/11/2026 | voir `CHANGELOG.md` |
| Recommandations, actualités, fanzine numérique | v1.4.0, v1.4.1 | 19/11/2026 | ✅ Livré le 19/11/2026 | voir `CHANGELOG.md` |
| Administration des produits et des commandes, inscription | v1.5.0 | 19/11/2026 | ✅ Livré le 19/11/2026 | voir `CHANGELOG.md` |
| Refonte de l'interface, images des produits, recherche et tri | v1.6.0 | 20/11/2026 | ✅ Livré le 20/11/2026 ; jamais publiée seule, son contenu est dans v1.7.0 | voir `CHANGELOG.md` |
| Indicateur 2 mesuré par SonarQube Cloud, porte qualité avant la production | v1.7.0 | 01/12/2026 | ✅ Livré le 01/12/2026 | #32 |
| Remédiation (après le POC) | — | 13/02/2027 | 🟡 En cours : R-08 fait le 01/12/2026, 13 actions ouvertes dont 12 portées par une issue (`docs/11-plan-remediation.md`) | #32, #73 à #83, #94 |

## Point d'avancement du 15/11/2026

Les jalons J3 et J4 sont livrés avec plus de dix semaines d'avance sur le rétroplanning ci-dessous, qui reste la référence initiale. Le temps gagné sert, par ordre de priorité :
1. aux répétitions chronométrées et à la vidéo de secours (#41), qui ne peuvent être faites que par le Lead Dev ;
2. à l'activation de SonarQube Cloud (#32), pour présenter l'indicateur 2 mesuré ;
3. aux actions P2 du plan de remédiation les moins coûteuses (R-07 routage des alertes, R-01 limitation de débit du catalogue), si elles n'exposent pas la démonstration à un risque : gel des changements maintenu à partir du 22/02/2027.

Écart à signaler : SonarQube Cloud, prévu en S5 avec US1 et US2, attend l'action du Lead Dev ; l'indicateur 2 n'est donc pas encore mesuré.

## Point d'avancement du 16/11/2026

Après vérification du backend, l'utilisateur a relevé l'absence d'interface. Arbitrage de périmètre : l'ADR-002 est révisé et le **site web minimal** (#92) est livré dans la journée, sur la marge gagnée en J3 et J4, sans toucher aux services : SPA React sécurisée (PKCE, jetons en mémoire, CSP stricte) et accessible, tests unitaires et de bout en bout, contrôles axe et ZAP à chaque déploiement. La démonstration de la soutenance passe désormais par le site ; la collection Bruno reste le plan B et sert aux cas d'erreur (401, 403, 404). Nouvelle action de remédiation : audit RGAA manuel avant mise en ligne (R-13).

## Point d'avancement du 07/12/2026

**Livré** : 14 versions publiées (v0.1.0 à v1.7.0), 52 issues dont 13 ouvertes, 22 user stories (US1 à US22) et cinq services plus le site. Les quatre indicateurs de qualité sont mesurés : couverture 95,0 %, dette 0,0 % et duplication 1,9 % (SonarQube Cloud, 01/12/2026), p95 de 7 ms au palier nominal et 0 % d'erreurs, aucune vulnérabilité critique ou haute corrigeable. L'audit du 01/12/2026 évalue 54 contrôles : 67 %, puis 73 % après corrections ; les exigences minimales du sujet sont couvertes. L'écart du 15/11 (indicateur 2 non mesuré) est résolu par v1.7.0.

**Support de soutenance** : refait selon le sommaire demandé (dix parties, 25 diapositives dont 2 d'annexe), minuté à 19 min 35 ; trame et questions du jury dans `docs/soutenance/support.md`.

**Reste à faire avant le 26/02/2027**, par ordre de priorité :
1. répétitions chronométrées et vidéo de secours (#41) ;
2. priorité P1 du plan de remédiation, qui bloque la production : Keycloak de production (R-02, #74), coffre de secrets (R-03, #75), audit RGAA manuel (R-13, #94), plus le chiffrement interne (R-05, #77) ;
3. priorité P2 au 15/12/2026 (R-01 #73, R-06 #78, R-07 #79, R-09 #80, R-14, issue à créer), puis P3 au 13/02/2027 (R-04 #76, R-10 #81, R-11 #82, R-12 #83) ;
4. gel des changements à partir du 22/02/2027.

## Rétroplanning — soutenance le vendredi 26/02/2027

15 semaines restent au 14/11/2026. Les squelettes des services (#24) sont avancés au jalon J2 et menés avec E2 : la CI mesure ainsi les indicateurs dès la première semaine. La trêve des fêtes porte des tâches courtes, et 2,5 semaines de marge sont réservées avant la soutenance (environ 17 % du temps restant), dont 4 jours de gel des changements.

```mermaid
gantt
    title Rétroplanning jusqu'à la soutenance du 26/02/2027
    dateFormat YYYY-MM-DD
    axisFormat %d/%m
    section J2 Expérimentations
    Squelettes des services et E2 qualité      :a1, 2026-11-16, 7d
    E1 Gateway, cert-manager, Keycloak        :a2, after a1, 7d
    E3 RabbitMQ sur Kubernetes                 :a3, after a2, 7d
    E4 Observabilité et synthèse               :a4, after a3, 7d
    v0.4.0                                     :milestone, m1, 2026-12-13, 0d
    section J3 POC
    US1, US2, SonarQube Cloud                  :b1, 2026-12-14, 7d
    Trêve - ADR-002, durcissement infra        :b2, after b1, 14d
    US3 saga de commande                       :b3, 2027-01-04, 7d
    US4 et tests d'acceptation                 :b4, after b3, 7d
    Kubernetes staging, US5, démo              :b5, after b4, 7d
    v0.5.0                                     :milestone, m2, 2027-01-24, 0d
    section J4 Sécurité et charge
    Charge JMeter et DAST ZAP                  :c1, 2027-01-25, 7d
    Analyse et plan de remédiation             :c2, after c1, 7d
    v0.6.0                                     :milestone, m3, 2027-02-07, 0d
    section J5 Soutenance
    Support de soutenance                      :d1, 2027-02-08, 7d
    Répétitions, vidéo, release v1.0.0         :d2, after d1, 7d
    Marge et gel des changements               :crit, d3, after d2, 4d
    Soutenance                                 :milestone, crit, m4, 2027-02-26, 0d
```

| Semaine | Dates | Objectif | Issues |
|---|---|---|---|
| S1 | 16/11 → 22/11 | Squelettes des 3 services, pipeline qualité mesuré (E2) | #24, #19 |
| S2 | 23/11 → 29/11 | E1 : Gateway API (Envoy Gateway), cert-manager, Keycloak sur kind | #18 |
| S3 | 30/11 → 06/12 | E3 : RabbitMQ, saga, DLQ, idempotence | #20 |
| S4 | 07/12 → 13/12 | E4 : observabilité ; synthèse adoption/rejet ; **v0.4.0** | #21, #22 |
| S5 | 14/12 → 20/12 | US1 catalogue, US2 authentification, SonarQube Cloud | #25, #26, #32 |
| Trêve | 21/12 → 03/01 | Tâches courtes : ADR-002 front-end, durcissement de l'infra locale, PR Dependabot | #34, #33 |
| S6 | 04/01 → 10/01 | US3 : commande et saga order ↔ stock | #27 |
| S7 | 11/01 → 17/01 | US4 historique, tests d'acceptation Cucumber en CI | #28, #30 |
| S8 | 18/01 → 24/01 | Manifestes Kubernetes et staging, US5, script de démo ; **v0.5.0** | #31, #29, #35 |
| S9 | 25/01 → 31/01 | Test de charge JMeter, DAST ZAP | #36, #37 |
| S10 | 01/02 → 07/02 | Analyse de sécurité, plan de remédiation ; **v0.6.0** | #38, #39 |
| S11 | 08/02 → 14/02 | Support de soutenance, schémas finaux | #40 |
| S12 | 15/02 → 21/02 | Répétitions chronométrées, vidéo de secours, **release v1.0.0** le 19/02 | #41 |
| Marge | 22/02 → 25/02 | Gel des changements : corrections bloquantes uniquement | – |

**Règles de pilotage** : point d'avancement chaque dimanche sur le kanban ; un jalon en retard de plus de 3 jours consomme la marge et déclenche un arbitrage de périmètre. Ordre de sacrifice si besoin : US5 (garder les métriques, alléger le dashboard), ADR-002 (démo par l'API), E4 (fusionnée avec US5).

## Jalon 1 — détail
| # | Issue | Document |
|---|---|---|
| 4 | Indicateurs qualité et dette technique | `04-indicateurs-qualite.md` |
| 5 | Schéma CI/CD détaillé | `02-cicd-pipeline.md` |
| 6 | Cycle DevSecOps complet | `05-cycle-devsecops.md` |
| 7 | Politique de tests | `06-politique-tests.md` |
| 8 | Politique de sécurité | `07-politique-securite.md` |
| 10 | Cartographie des compétences | `08-competences.md` |
| 12 | Action de formation | `09-formation.md` |

## Industrialisation (v0.3.0) — détail
| # | Issue | Livrable |
|---|---|---|
| 13 | Gouvernance du dépôt | `CONTRIBUTING.md`, `10-gouvernance-depot.md`, modèles d'issues et de PR |
| 15 | Pipelines GitHub Actions | `.github/workflows/`, `02-cicd-pipeline.md` |
| 16 | CI rouge (trivy-action supprimé) | Actions épinglées par SHA |
| 17 | Audit du projet | `audit/audit-2026-11-14.md` |
