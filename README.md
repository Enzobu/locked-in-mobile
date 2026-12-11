# Locked In Mobile

[![CI](https://github.com/Enzobu/locked-in-mobile/actions/workflows/ci.yml/badge.svg?branch=dev)](https://github.com/Enzobu/locked-in-mobile/actions/workflows/ci.yml)

Application mobile Flutter de réservation de casiers (lockers).

## Démarrage

```sh
flutter pub get
flutter gen-l10n
flutter run --dart-define-from-file=config/dev.json   # ou : make run
```

L'app n'a aucune URL ni clé par défaut : sans `--dart-define-from-file`, elle
refuse de démarrer. `make help` liste les commandes (vérifications, builds de
release). Sans Flutter installé : `make docker-check`.

## Configuration et release

Environnements (`config/*.json`), signature Android et iOS, builds de
release, versionnage, Sentry et version minimale : voir
[docs/release.md](docs/release.md).

