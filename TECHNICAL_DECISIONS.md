# AfreeBot - Décisions techniques
Statut : propositions, à confirmer après l'audit du code.

| # | Décision | Justification |
|---|----------|---------------|
| 1 | Saisie manuelle et import CSV ; aucune connexion automatique à Afree | Aucune API officielle identifiée |
| 2 | Pas de service d'accessibilité, de scraping ni d'automatisation d'engagement | Règle du projet |
| 3 | Données d'activité locales d'abord (SQLite via drift) | Fonctionne hors ligne, moins de données à protéger |
| 4 | Backend FastAPI + PostgreSQL limité aux comptes et licences au MVP | Périmètre réduit |
| 5 | Licence : jeton signé Ed25519 par le serveur, clé publique dans l'app, tolérance hors ligne de 7 jours | Aucun secret dans l'APK. Ne bloque pas un APK modifié |
| 6 | Mots de passe hachés (Argon2), jetons courts + rafraîchissement, stockage sécurisé Android | Sécurité des sessions |
| 7 | Montants stockés en entiers avec code devise | Pas d'erreurs d'arrondi |
| 8 | Riverpod + GoRouter, Material 3 | Demandé |
| 9 | WorkManager absent du MVP | Aucune tâche de fond nécessaire |
| 10 | Ne pas toucher à Gradle avant l'audit | Le projet démarre déjà |

## Architecture
lib/
  main.dart
  app/            (app.dart, router/, theme/)
  core/           (database/, network/, errors/, utils/, widgets/)
  features/
    authentication/ licenses/ dashboard/ activities/ statistics/ goals/ control/ settings/

Écarts avec la structure proposée :
- history devient activities : saisie, import et historique partagent les mêmes données.
- afree_integration devient control : pas d'intégration tant qu'il n'y a pas d'API.
- shared/ fusionné dans core/ : évite deux dossiers de widgets.
- data/domain/presentation créés seulement quand ils ont un contenu.

## Modèle de données
Local : activity(id, date, category[short|video], amount_minor, currency, source[manual|csv], note), goal(id, period, target_minor, currency)
Serveur : user(id, email unique, password_hash), license(id, user_id, plan, expires_at, revoked), device(id, license_id, public_id)

## Navigation
Connexion -> (licence) -> Tableau de bord | Historique | Statistiques | Contrôle | Réglages
