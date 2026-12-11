# Configuration, signature et release

Ce document couvre la configuration par environnement (#105), les identifiants
et la signature (#106), la construction des releases (#107), le suivi des
plantages (#131) et la version minimale (#145).

## 1. Configuration par environnement (#105)

Toute la configuration est injectée à la compilation avec
`--dart-define-from-file=config/<env>.json`. Le code ne contient **aucune
valeur par défaut** : sans fichier, l'app refuse de démarrer
(`InvalidAppConfigException`), et `scripts/release.sh` refuse de construire.

| Fichier | Versionné | Usage |
|---|---|---|
| `config/dev.json` | oui | développement, CI des PR |
| `config/staging.example.json` | oui (modèle) | copier en `config/staging.json` |
| `config/prod.example.json` | oui (modèle) | copier en `config/prod.json` |
| `config/staging.json`, `config/prod.json` | **non** (`.gitignore`) | builds de recette et de production |

Clés :

| Clé | Rôle | Règles (`lib/core/config/app_config.dart`) |
|---|---|---|
| `APP_ENV` | `dev`, `staging` ou `prod` | obligatoire |
| `API_BASE_URL` | URL de l'API, sans `/` final | obligatoire, `https` hors dev |
| `STRIPE_PUBLISHABLE_KEY` | clé publique Stripe | `pk_live_` en prod, `pk_test_` ailleurs |
| `SENTRY_DSN` | DSN du projet Sentry mobile | facultatif (vide = pas d'envoi) |
| `APP_CONFIG_URL` | JSON de version minimale (§5) | obligatoire en prod |

Vérifier un fichier : `dart run tool/check_config.dart config/prod.json`
(ou `make config-check ENV=prod`).

Lancer l'app : `flutter run --dart-define-from-file=config/dev.json`
(ou `make run`). Pour un backend local sur l'émulateur Android, copier
`dev.json` et mettre `"API_BASE_URL": "http://10.0.2.2:8000"` (le `http` est
accepté en dev uniquement).

## 2. Identifiant d'application (#106)

**`com.lockedin.mobile`**, identique sur Android (`applicationId`,
`namespace`, package Kotlin) et iOS (`PRODUCT_BUNDLE_IDENTIFIER`). C'est la
valeur déjà utilisée par la carte (`userAgentPackageName`). Elle est
définitive dès la première publication sur un store.

## 3. Signature

### Android

1. Créer la clé d'upload (une seule fois, à conserver dans le coffre de
   l'équipe avec ses mots de passe) :
   ```sh
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
2. Copier `android/key.properties.example` en `android/key.properties` et le
   remplir. Les deux fichiers sont ignorés par git (`*.jks`, `key.properties`).
3. Dans la Play Console, activer **Play App Signing** : Google conserve la
   clé de signature de l'app, la clé ci-dessus ne sert qu'à l'upload et peut
   être réinitialisée en cas de perte.

Sans `key.properties`, le build release est signé avec la clé de debug
(installable, refusé par le Play Store) : c'est le cas de la CI des PR.
`scripts/release.sh` refuse un build `staging` ou `prod` dans ce cas.

### iOS (sur un Mac)

1. Compte Apple Developer de l'équipe, identifiant `com.lockedin.mobile`
   enregistré dans *Certificates, Identifiers & Profiles*, fiche créée dans
   App Store Connect.
2. Copier `ios/Flutter/Signing.xcconfig.example` en
   `ios/Flutter/Signing.xcconfig` (ignoré par git) et y mettre le Team ID.
3. Signature automatique : Xcode crée certificats et profils (Xcode >
   Settings > Accounts avec un compte de l'équipe).
4. `cd ios && pod install` met à jour `Podfile.lock` après l'ajout de
   `sentry_flutter`, `package_info_plus` et `url_launcher` : à committer.

`ITSAppUsesNonExemptEncryption = false` est déclaré dans `Info.plist` : l'app
n'utilise que le HTTPS du système, exempté des formalités d'export.

## 4. Construire une release (#107)

Pas de CI automatique sur push (décision de l'équipe) : la release se fait à
la main, en local ou avec le workflow manuel.

```sh
make appbundle ENV=prod   # Android, pour la Play Console
make ipa ENV=prod         # iOS, pour App Store Connect (macOS)
make apk ENV=staging      # APK installable directement
```

`scripts/release.sh <apk|appbundle|ipa> <env>` :

1. valide `config/<env>.json` (mêmes règles qu'au démarrage) ;
2. exige la signature et un arbre git propre pour `staging` et `prod` ;
3. calcule la version : **nom** = `version` de `pubspec.yaml` (semver, à
   incrémenter dans une PR), **numéro de build** = nombre de commits de
   `HEAD` (`git rev-list --count HEAD`), ou `BUILD_NUMBER` s'il est fourni ;
4. construit en `--obfuscate --split-debug-info` ; les symboles et la table
   d'obfuscation vont dans `build/symbols/<version>+<build>/<plateforme>/` ;
5. envoie ces symboles à Sentry si `SENTRY_AUTH_TOKEN`, `SENTRY_ORG` et
   `SENTRY_PROJECT` sont définis. Sinon, **conserver ce dossier** pour chaque
   build publié : sans lui, les traces de plantage restent illisibles.

Le numéro de build par nombre de commits est croissant tant que les releases
partent de `main` ou de `dev`. Pour republier le même commit (rejet du
store), passer `BUILD_NUMBER=<n+1>`.

### Workflow manuel (`.github/workflows/release.yml`)

*Actions > Release > Run workflow*, choix `staging` ou `prod`. Il construit
l'App Bundle signé avec le même script et conserve `.aab` et symboles 90
jours. Option : compilation iOS non signée sur runner macOS (vérification
seulement). Les actions sont épinglées par SHA.

À créer dans *Settings > Environments*, pour `staging` et `prod` :

| Nom | Type | Contenu |
|---|---|---|
| `APP_CONFIG_JSON` | secret | contenu de `config/<env>.json` |
| `ANDROID_KEYSTORE_BASE64` | secret | `base64 -w0 upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | secret | mot de passe du keystore |
| `ANDROID_KEY_ALIAS` | secret | `upload` |
| `ANDROID_KEY_PASSWORD` | secret | mot de passe de la clé |
| `SENTRY_AUTH_TOKEN` | secret | jeton Sentry (scope `project:releases`) |
| `SENTRY_ORG`, `SENTRY_PROJECT` | variables | organisation et projet Sentry |

Restreindre l'environnement `prod` à la branche `main` et à des relecteurs
(*Deployment protection rules*).

## 5. Version minimale et mise à jour forcée (#145)

Chaque requête API envoie `X-App-Version` (`1.2.3`), `X-App-Build` et
`X-App-Platform` (`android` ou `ios`).

L'app est bloquée sur l'écran « Mise à jour requise » quand :

- la version est inférieure au minimum publié dans le JSON de
  `APP_CONFIG_URL`, lu au démarrage et à chaque retour au premier plan ;
- ou l'API répond **426 Upgrade Required** à une requête.

Le JSON est un simple fichier statique (stockage objet, CDN, dossier public
du serveur web) ; aucun endpoint backend n'est nécessaire :

```json
{
  "minimum_version": { "android": "1.0.0", "ios": "1.0.0" },
  "store_url": {
    "android": "https://play.google.com/store/apps/details?id=com.lockedin.mobile",
    "ios": "https://apps.apple.com/app/id0000000000"
  }
}
```

Si le fichier est injoignable ou invalide, l'app **n'est pas bloquée**
(échec ouvert) : une panne du fichier ne doit pas rendre l'app inutilisable.
Pour forcer une mise à jour : publier la nouvelle version sur les stores,
attendre sa validation, puis relever `minimum_version`.

## 6. Suivi des plantages (#131)

Sentry (`sentry_flutter`), comme le backend (#135). Actif seulement si
`SENTRY_DSN` est renseigné ; un projet Sentry dédié au mobile est conseillé.

- `FlutterError.onError` et `PlatformDispatcher.instance.onError` sont
  installés au démarrage (`lib/core/monitoring/crash_reporting.dart`) ; Sentry
  s'y ajoute quand il est configuré.
- Données personnelles : `sendDefaultPii` désactivé (pas d'adresse IP), pas
  de capture d'écran, pas de traçage de performance. L'utilisateur n'est
  identifié que par son identifiant client numérique (pseudonyme), jamais
  par son e-mail ou son nom.
- `CrashReporting.recordError(error, stack)` signale une erreur interceptée.
- Les journaux réseau (`LogInterceptor`, qui contiennent mots de passe et
  JWT) ne sont plus actifs qu'en debug.

À mentionner dans la politique de confidentialité : sous-traitant Sentry
(région UE conseillée), données techniques de plantage et identifiant client
pseudonyme, base légale intérêt légitime (stabilité du service).
