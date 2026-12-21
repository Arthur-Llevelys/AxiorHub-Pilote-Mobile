# Historique des versions

## [5.6.128-mobile.1](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/tag/v5.6.128-mobile.1) · 21 décembre 2026

Première préversion pour Android et iPhone. Les deux clients utilisent le serveur AxiorHub Pilote 5.6.128 corrigé, à déployer séparément.

- Quatre onglets pour les relectures, les dossiers, les courriels et les délais.
- Accès à Aujourd’hui, à l’assistant et aux tâches. Le résumé affiche les brouillons, les échéances proches et les points à décider.
- Connexion HTTPS par adresse ou invitation, verrouillage local et oubli du serveur.

### Vérifications effectuées

| Composant | Résultat |
| --- | --- |
| Android | APK assemblé, alignement et signature de test v3 vérifiés. Les 31 contrôles Java de routage réussissent. |
| Serveur de test | Les sept pages et le résumé répondent avec le statut 200 après association fictive. Le résumé renvoie 401 sans session. Ces essais WSGI locaux ne couvrent pas le réseau du téléphone. |
| Suite de mobilité du serveur | 24 tests sur 25 passent sous Windows. Le contrôle des permissions Unix de la clé VAPID reste à rejouer sous Linux avant activation des notifications web. |
| iPhone | Structure du projet contrôlée. Compilation Swift, signature et exécution sur simulateur et appareil à réaliser sur Mac. |

Aucun essai sur appareil physique à ce stade. Aucune distribution sur Google Play, TestFlight ou l’App Store. [Liste de tests avant utilisation](TESTS.md).
