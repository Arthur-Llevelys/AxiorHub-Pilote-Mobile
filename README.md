<p align="center">
  <img src="Android/app/src/main/res/drawable-nodpi/pilote.png" width="88" alt="AxiorHub Pilote">
</p>

<h1 align="center">AxiorHub Pilote Mobile</h1>

<p align="center">Retrouvez les brouillons à relire, les dossiers, les courriels et les échéances de votre cabinet sur Android et iPhone.</p>

<p align="center">
  <a href="https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/tag/v5.6.128-mobile.1"><strong>Version d’essai 5.6.128-mobile.1</strong></a> ·
  <a href="https://github.com/Arthur-Llevelys/AxiorHub-Pilote">Serveur AxiorHub Pilote</a> ·
  <a href="README.en.md">English</a>
</p>

## Choisir sa version

| Téléphone | Téléchargement | Installation |
| --- | --- | --- |
| **Android 9 ou ultérieur** | [APK de test](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-Android-test.apk) | [Installer et connecter Android](Android/README.md) |
| **iPhone avec iOS 16 ou ultérieur** | [Projet Xcode pour Mac](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-iPhone-Xcode.zip) | [Compiler et signer sur Mac](iPhone/README.md) |
| **iPhone sans Mac** | Accès web avec Safari | [Ajouter Pilote à l’écran d’accueil](iPhone/README.md#avec-safari) |

> [!IMPORTANT]
> Utilisez un compte de démonstration et des dossiers fictifs. Ces applications nécessitent un serveur AxiorHub Pilote accessible en HTTPS. Les essais sur téléphone restent à effectuer. Le ZIP iPhone contient le code source. Aucun IPA signé ni accès TestFlight n’est proposé.

## Première connexion

1. **Vérifiez l’accès au serveur** depuis le navigateur du téléphone. Demandez à l’administrateur l’adresse de votre instance de test AxiorHub Pilote 5.6.128 corrigée. Conservez son chemin éventuel, par exemple `https://pilote.exemple.fr/agent-courriel`.
2. **Activez le verrouillage du téléphone** et ouvrez l’application. Saisissez l’adresse de base du serveur ou collez le lien à usage unique fourni par le cabinet. Vérifiez le domaine avant de poursuivre.
3. **Connectez-vous** avec le second facteur si demandé, ou confirmez l’association. Ouvrez **À relire** pour retrouver les brouillons, puis **Menu → Mon résumé** pour voir les compteurs.

Pour associer un téléphone, ouvrez **Paramètres → Téléphones associés** ou **Accès à distance** depuis votre ordinateur. Transférez le lien du QR code par un canal de confiance. L’application accepte le lien collé. Si vous scannez le code dans le navigateur, la session reste distincte.

## Utilisation

| Accès | Fonction |
| --- | --- |
| À relire | Reprendre les éléments en attente de relecture |
| Dossiers et Courriels | Consulter une affaire ou retrouver un échange |
| Délais | Vérifier les échéances |
| Menu | Ouvrir Aujourd’hui, Assistant, Mes tâches ou Mon résumé |

Enregistrez votre saisie avant de changer d’onglet. Pour les téléchargements et certains éditeurs, ouvrez l’espace dans le navigateur du téléphone. Une nouvelle connexion peut être demandée.

Les applications affichent les pages du serveur dans Android WebView et iOS WKWebView. Les droits, les traitements IA et les correctifs métier dépendent de votre instance. L’installation mobile laisse le serveur inchangé. Une connexion réseau est nécessaire. Cette version ne propose ni IA embarquée ni notifications natives.

## Aide et développement

- [Diagnostic de connexion, confidentialité et tests sur appareil](TESTS.md)
- [Compiler Android](Android/README.md#compiler-sous-windows) · [Vérifier le projet iPhone](iPhone/README.md#avec-xcode)
- [Historique et contrôles effectués](CHANGELOG.md) · [Empreintes SHA-256](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/SHA256SUMS.txt) · [Toutes les versions](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases)

Pour [signaler un bogue](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/issues), indiquez la version, le modèle de téléphone, les étapes et le résultat attendu avec des données fictives. Les tickets sont publics. N’y publiez aucun document, identifiant, lien d’association, journal brut ou renseignement sur un client.

[Licence Apache 2.0](LICENSE)
