# Textes légaux (brouillons provisoires)

Brouillons rédigés pour débloquer l'intégration (TK-058, #109). **Ils ne sont pas
validés juridiquement** : un juriste doit les relire avant la mise en production.

| Document | Fichier | URL publique attendue | Version (backend) |
|---|---|---|---|
| CGU | `terms-of-service.md` | `{LEGAL_DOCUMENTS_BASE_URL}/terms-of-service` | `2026-12-11` |
| CGV | `terms-of-sale.md` | `{LEGAL_DOCUMENTS_BASE_URL}/terms-of-sale` | `2026-12-11` |
| Confidentialité | `privacy-policy.md` | `{LEGAL_DOCUMENTS_BASE_URL}/privacy-policy` | `2026-12-11` |
| Mentions légales | `legal-notice.md` | `https://lockedin.enzo-palermo.com/legal/legal-notice` | non versionnées |

- Les URL et versions en vigueur sont servies par `GET /api/legal/documents`
  (backend, variable `LEGAL_DOCUMENTS_BASE_URL`). L'app les ouvre telles quelles.
- Sans réponse de l'API, l'app retombe sur `https://lockedin.enzo-palermo.com/legal/…`
  (`lib/core/constants/app_links.dart`, surchargeable par `--dart-define=WEBSITE_BASE_URL=…`).
- Toute modification d'un texte accepté (CGU, CGV, confidentialité) impose une
  nouvelle version côté backend : les clients devront l'accepter avant de réserver.
- Page web de demande de suppression de compte (fiche Google Play) :
  `https://lockedin.enzo-palermo.com/account-deletion`, à créer. Elle doit expliquer
  la suppression dans l'app (Profil > Données et compte > Supprimer mon compte) et
  proposer une demande par email au support.
- Les champs `[À compléter]` dépendent de la structure juridique de l'exploitant.
