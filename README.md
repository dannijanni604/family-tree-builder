# Family Tree Builder

Flutter app (Android / iOS / Web) to build, explore and share family trees.
Offline-first: everything is stored locally as JSON via `shared_preferences`;
an optional REST backend can be configured in Settings for sync.

## Features (v1 + phase 2 connect/matching)

- Multiple families/trees: create, rename, delete.
- Members: add/edit/delete with name, gender, birth/death dates, notes and
  initials avatars. Relationships: father, mother, spouse (kept reciprocal);
  children and siblings are derived.
- Interactive tree canvas: pan/zoom (`InteractiveViewer`), generation rows,
  spouse + parent/child connectors (`CustomPaint`), tap a person for a
  detail sheet with tappable relatives.
- Search members (name/notes), statistics (members, generations, gender,
  living/deceased, oldest/youngest).
- Export/import JSON via copy/paste dialogs (one tree, a list, or
  `{trees: [...]}`).
- Demo family seeded on first run.
- Languages: English, Urdu (RTL), Arabic (RTL), Hindi, Spanish — ARB files in
  `lib/l10n/`, `flutter gen-l10n`, persisted language picker. All UI strings
  localized with placeholder parity across locales.
- Light/dark/system theme (persisted), modern Material 3 design.
- **Connect Family** (people icon): family invite code `FTB-XXXX-XXXX`
  to share/join and bind your profile, privacy controls (discoverable
  opt-in, hide living), possible-relative recommendations including
  **common-ancestor** matching (works offline between local trees and
  online against discoverable families), link requests accept/reject,
  relationship/cousin finder. Competitor research: `docs/competitor-research.md`.
- API client stub (`lib/services/api_client.dart`, `http` package): base URL
  configurable in Settings, offline local mode by default. When a URL is set,
  sync push/pull uses `POST /auth`, `GET|POST /trees`, `PUT /trees/:id`,
  `GET|PUT /trees/:id/members` with the same JSON shape as local storage.

## Run / verify

```sh
flutter pub get
flutter gen-l10n   # regenerates lib/l10n/app_localizations*.dart
flutter analyze
flutter test
flutter run        # or: flutter build web --release
```

Dependencies are intentionally minimal: `shared_preferences`, `http`,
`intl` + `flutter_localizations` (SDK).

## Backend (Node.js)

Entire backend in `backend/` — Express + TypeScript + SQLite, JWT auth, trees/members CRUD, sharing, export/import. See [backend/README.md](backend/README.md).

```bash
cd backend && cp .env.example .env && npm install && npm run build && npm start
```

## Phase 3 enhancements

- Photos/media per member (photo URL + gallery), birth/death places,
  occupation, marriage date.
- Life events, memories/stories, family **timeline** tab and **places**
  tab (OpenStreetMap links).
- **Insights** tab: stats, average/longest lifespan, most children,
  surname counts, profile completeness, upcoming birthday/anniversary/
  remembrance reminders.
- Duplicate detection with one-tap merge (photos/events/links move over).
- Search filters (living/deceased/with photo/with memories/roots).
- GEDCOM 5.5.1 export **and import**, printable SVG poster and PDF export.
- Onboarding card, accessibility semantics on avatars/photos/progress.
- Backend: member photo/place/occupation/marriage fields, `life_events`,
  `memories`, `media` CRUD, `/timeline`, `/places`, `/reminders`,
  `/insights`, `/duplicates`, member merge, `/trees/import-gedcom`,
  `/poster.svg`.
