# Local commands of the project (#107). `make help` lists them.
# ENV selects config/<ENV>.json: dev (default), staging or prod.

ENV ?= dev
FLUTTER ?= flutter
DART ?= dart
FLUTTER_IMAGE ?= ghcr.io/cirruslabs/flutter:3.41.3
CONFIG := config/$(ENV).json

.DEFAULT_GOAL := help
.PHONY: help get check analyze format test config-check run apk appbundle ipa ios-check docker-check

help: ## List the commands
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-14s %s\n", $$1, $$2}'

get: ## Fetch packages and generate the translations
	$(FLUTTER) pub get
	$(FLUTTER) gen-l10n

analyze: get ## Static analysis
	$(FLUTTER) analyze

format: ## Check formatting
	$(DART) format --set-exit-if-changed .

test: get ## Run the tests
	$(FLUTTER) test

check: analyze format test config-check ## Everything the CI checks on a pull request

config-check: ## Validate config/$(ENV).json
	$(DART) run tool/check_config.dart $(CONFIG)

run: ## Run the app with config/$(ENV).json
	$(FLUTTER) run --dart-define-from-file=$(CONFIG)

apk: ## Release APK for $(ENV) (scripts/release.sh)
	FLUTTER=$(FLUTTER) DART=$(DART) scripts/release.sh apk $(ENV)

appbundle: ## Release Android App Bundle for $(ENV), for the Play Store
	FLUTTER=$(FLUTTER) DART=$(DART) scripts/release.sh appbundle $(ENV)

ipa: ## Release IPA for $(ENV), for App Store Connect (macOS only)
	FLUTTER=$(FLUTTER) DART=$(DART) scripts/release.sh ipa $(ENV)

ios-check: ## Compile iOS in release without signing (macOS only)
	$(FLUTTER) build ios --release --no-codesign --dart-define-from-file=$(CONFIG)

# The image has no make: the checks are spelled out. It runs as root (the SDK
# is not writable otherwise), so the files are given back to the user after.
docker-check: ## Same checks inside the Flutter image of the CI (no local Flutter needed)
	docker run --rm -v "$(CURDIR)":/app -w /app $(FLUTTER_IMAGE) sh -c \
	  'git config --global --add safe.directory "*"; \
	  flutter pub get && flutter gen-l10n && flutter analyze && \
	  dart format --set-exit-if-changed . && flutter test && \
	  dart run tool/check_config.dart config/dev.json; \
	  rc=$$?; chown -R $(shell id -u):$(shell id -g) /app; exit $$rc'
