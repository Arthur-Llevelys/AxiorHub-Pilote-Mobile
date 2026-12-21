# Android · Installer AxiorHub Pilote

**Android 9 minimum** · WebView à jour · Verrouillage de l’écran activé · Instance de test AxiorHub Pilote 5.6.128 corrigée accessible en HTTPS

## Installer l’APK

1. Sur un appareil de test autorisé, [téléchargez l’APK](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/AxiorHub-Pilote-5.6.128-Android-test.apk). Si vous utilisez un ordinateur, vérifiez l’empreinte ci-dessous avant de transférer le fichier.
2. Ouvrez le fichier depuis **Téléchargements**, puis choisissez **Installer**. Si Android demande l’autorisation d’installer depuis cette source, accordez-la uniquement si la politique du cabinet le permet, puis retirez-la après l’installation. Si l’appareil est administré et bloque cette opération, contactez l’administrateur.
3. Lancez Pilote et déverrouillez le téléphone. Dans **Adresse HTTPS ou invitation**, collez l’adresse du serveur, par exemple `https://pilote.exemple.fr`, en conservant le chemin de l’installation si elle se trouve dans un sous-dossier.
4. Vérifiez le domaine, puis connectez-vous avec un compte fictif. Pour associer l’appareil, vous pouvez également coller un lien d’invitation à usage unique obtenu depuis les paramètres sur ordinateur.
5. Ouvrez **À relire** et **Menu → Mon résumé**. Comparez les compteurs avec ceux de la même instance sur ordinateur.

L’APK est signé avec une clé d’essai. Il déclare uniquement la permission Internet. Une installation compilée avec une autre clé peut nécessiter la désinstallation de l’essai précédent. Enregistrez vos modifications, révoquez l’association précédente et prévoyez de vous reconnecter.

## Vérifier le fichier sous Windows

Depuis le dossier du téléchargement, lancez PowerShell.

```powershell
Get-FileHash .\AxiorHub-Pilote-5.6.128-Android-test.apk -Algorithm SHA256
```

L’empreinte du fichier doit être identique à celle-ci, indépendamment des majuscules.

```text
9e675e3bbbfc773bd4ad4ab79dd74a2345f8420236bff0244706a596015176cd
```

Si elle diffère, n’installez pas le fichier. [Consulter les empreintes de la préversion](https://github.com/Arthur-Llevelys/AxiorHub-Pilote-Mobile/releases/download/v5.6.128-mobile.1/SHA256SUMS.txt).

## Compiler sous Windows

Le projet Java utilise l’identifiant `com.axiorhub.pilote.mobile` et cible l’API 36. Installez Android Studio avec JBR 21, Android SDK Platform 36 et Build Tools 36.0.0. Dans PowerShell, depuis le dossier Android, exécutez le script fourni.

```powershell
.\build-test.ps1
```

Pour un SDK ou un JDK installé ailleurs, précisez ses dossiers.

```powershell
.\build-test.ps1 -Sdk "D:\Android\Sdk" -Jdk "D:\Java\jdk-21"
```

Le script exécute les contrôles Java, compile, assemble, signe et vérifie `build/AxiorHub-Pilote-5.6.128-Android-test.apk`. Il crée localement une clé de développement dans `build/`. Conservez-la hors de Git et utilisez une identité distincte pour toute distribution de production. Une compilation locale aura normalement une empreinte différente du fichier publié.

Les fichiers Gradle permettent d’ouvrir le projet dans l’IDE. Le dépôt ne fournit pas de wrapper Gradle. Le script PowerShell est la méthode de compilation vérifiée.

[Retour à l’accueil](../README.md) · [Dépannage et tests](../TESTS.md)
