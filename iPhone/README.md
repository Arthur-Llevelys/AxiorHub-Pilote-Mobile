# iPhone · Utiliser AxiorHub Pilote

Vous pouvez essayer l’interface web dans Safari ou compiler l’application Swift avec Xcode. Le projet Swift cible iOS 16 ou ultérieur. Il contient une navigation dédiée, un résumé et un verrouillage local. La compilation sur Mac et les essais sur iPhone restent à effectuer.

Utilisez un compte fictif sur une instance de test AxiorHub Pilote 5.6.128 corrigée, accessible en HTTPS. Aucun certificat de signature ni IPA prêt à installer n’est fourni.

## Avec Safari

1. Dans Safari sur l’iPhone, connectez-vous à l’adresse de l’installation. Ouvrez sa page `/mobile?vue=file`. Pour une installation en sous-dossier, l’adresse peut être `https://pilote.exemple.fr/agent-courriel/mobile?vue=file`.
2. Vérifiez que l’adresse ne contient aucun jeton d’invitation. Touchez **Partager → Sur l’écran d’accueil**.
3. Si l’option apparaît, activez **Ouvrir comme app web**, puis touchez **Ajouter**. Ouvrez l’icône et reconnectez-vous si nécessaire.

Ce raccourci lance l’application web du serveur. L’accueil peut s’ouvrir sur **Aujourd’hui**. Les commandes et le verrouillage propres à l’application Swift nécessitent la compilation ci-dessous.

## Avec Xcode

1. Sur un Mac équipé de Xcode et du SDK iOS, décompressez [le projet iPhone](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-iPhone-Xcode.zip) et ouvrez le dossier `iPhone`. Dans un clone du dépôt, partez du même dossier.
2. Dans Terminal, lancez les vérifications depuis le dossier contenant `Pilote.xcodeproj`.

   ```bash
   bash verifier-mac.sh
   open Pilote.xcodeproj
   ```

   Le script contrôle les fichiers de configuration, exécute les tests Swift et tente une compilation pour simulateur sans signature. En cas d’échec, examinez la première erreur avant de poursuivre.
3. Dans Xcode, sélectionnez le schéma **Pilote** et un simulateur compatible. Configurez l’authentification simulée pour tester le verrouillage.
4. Pour un iPhone physique, ouvrez la cible **Pilote → Signing & Capabilities**. Sélectionnez votre équipe Apple, activez la signature automatique et adaptez l’identifiant `com.axiorhub.pilote.mobile` si nécessaire. Sélectionnez votre iPhone, puis **Product → Run**.
5. Activez le code de l’iPhone. Dans l’application, entrez l’adresse HTTPS de base de votre instance avec son chemin éventuel ou collez une invitation valide. Vérifiez le domaine et connectez-vous. Testez le retour après une minute en arrière-plan.

La session WebKit peut persister. Utilisez **Oublier ce serveur** pour effacer les données web de l’application et retirez séparément le téléphone dans les paramètres du serveur. Safari possède sa propre session.

## Pour le développeur

Le fichier `verification-mac.yml` est un exemple facultatif, inactif dans ce dossier. Il suppose que le contenu du dossier iPhone est à la racine d’un dépôt dédié. Il produit uniquement une compilation pour simulateur.

Pour préparer TestFlight après validation sur appareil, sélectionnez une destination iOS générique, puis **Product → Archive**. Vérifiez la signature de distribution, les métadonnées et les déclarations de confidentialité avant toute soumission.

[Guide Apple pour Xcode](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [Guide Apple pour Safari](https://support.apple.com/fr-fr/guide/iphone/iph42ab2f3a7/ios) · [Accueil du projet](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile)
