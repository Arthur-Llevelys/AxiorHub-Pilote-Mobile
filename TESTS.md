# Connexion et essais sur téléphone

Commencez avec un compte fictif et un jeu de démonstration sur une instance isolée. Assurez-vous que les correctifs 5.6.128 sont installés sur le serveur. Les applications mobiles ne vérifient pas leur présence.

## Résoudre un problème de connexion

| Symptôme | Vérification |
| --- | --- |
| Serveur inaccessible | Testez l’adresse dans le navigateur du téléphone, sur le réseau autorisé. Une instance liée à 127.0.0.1 sur le PC reste inaccessible depuis le téléphone. |
| Adresse refusée | Saisissez l’URL HTTPS du moteur avec son préfixe. Cette version accepte un nom DNS ASCII ou une IPv4, sans identifiant dans l’URL. Les IPv6 littérales ne sont pas prises en charge. |
| Erreur de certificat | Faites vérifier le certificat, sa chaîne et le nom du serveur par l’administrateur. N’ignorez pas l’alerte. |
| Invitation expirée ou déjà utilisée | Générez un nouveau lien sur ordinateur et collez-le directement dans l’application. Évitez de l’ouvrir d’abord dans le navigateur. |
| Connexion demandée à nouveau | Safari, le navigateur Android et les clients mobiles ont des sessions distinctes. Si la connexion passe par un autre domaine, faites vérifier la compatibilité avec cette version. |
| Résumé indisponible | Vérifiez la session, les droits du compte et la disponibilité de la route de résumé sur le serveur. |
| PDF ou éditeur inaccessible | Enregistrez la saisie et ouvrez l’espace dans le navigateur via le menu. Reconnectez-vous si nécessaire. |

## Confidentialité et fin d’essai

Le client retient l’adresse du serveur. Des cookies et des données web peuvent rester sur le téléphone. Le verrouillage local prévu au démarrage et après une minute en arrière-plan ne révoque pas la session serveur.

1. Enregistrez le travail en cours et déconnectez-vous.
2. Choisissez **Menu → Oublier ce serveur**. Si vous avez aussi utilisé Safari ou un autre navigateur, fermez séparément sa session et vérifiez les fichiers téléchargés.
3. Retirez l’appareil associé dans les paramètres du compte sur ordinateur. En cas de perte du téléphone, procédez immédiatement à cette révocation côté serveur.

## Recette à exécuter sur chaque plateforme

Consignez la version du système, le modèle, la version du serveur et le profil testé. Utilisez uniquement des exemples fictifs.

- [ ] Connexion avec deuxième facteur puis association par invitation. Vérifier le refus d’une invitation déjà utilisée.
- [ ] Comparaison des compteurs avec l’ordinateur. Vérifier les droits avec un compte restreint et un dossier interdit.
- [ ] Ouverture d’un brouillon sans envoi, sauvegarde, changement d’onglet, retour arrière, clavier et rotation.
- [ ] PDF, ajout d’une pièce fictive, éditeur et reprise après ouverture du navigateur.
- [ ] Mise en arrière-plan pendant plus d’une minute, contrôle de l’aperçu dans le sélecteur d’applications et nouveau déverrouillage.
- [ ] Mode avion, retour du réseau, refus d’un certificat non reconnu et expiration de session.
- [ ] Révocation à distance, effacement local puis tentative d’accès après redémarrage de l’application.

[Accueil](README.md) · [Android](Android/README.md) · [iPhone](iPhone/README.md)
