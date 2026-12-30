# Family Tree Builder

Flutter app (Android / iOS / Web) to build, explore and share family trees.
Offline-first: everything is stored locally as JSON via `shared_preferences`;
an optional REST backend can be configured in Settings for sync.

## Features (v1 + phase 2 connect/matching)

- **One person, one family**: create your family or join one with a
  family code — never both, never a second one. Creating/joining
  another family is blocked (explained in the UI; backend returns
  `409 one_family_only`) until you leave/unbind with confirmation.
  Inside your one family you add people of every generation: parents,
  grandparents, great-grandfather and great-grandmother (member
  detail → Add father / Add mother, repeated upwards). Imports
  (JSON/GEDCOM) merge their people into your one family. Older
  multi-family data is migrated by merging everyone into one family.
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
  **common-ancestor** matching (online against discoverable families), link requests accept/reject,
  relationship/cousin finder. Competitor research: `docs/competitor-research.md`.
- **Photo albums**: shared family albums — one relative uploads
  (multi-pick, compressed, caption), everyone in the family views and
  downloads (full-screen viewer, save/share). Album visibility:
  whole family or editors-only (backend enforces: viewers read/download
  family albums, editors upload/manage). Demo album seeded.
- **Notifications**: centre (bell + unread badge) for birthdays,
  wedding anniversaries, remembrance days, new members, link requests
  and album photos; settings per kind + remind-days-before slider.
  On-device local reminders scheduled 9am on the day and lead days
  before (`flutter_local_notifications`, Android/iOS; web uses the
  in-app centre). Backend notifies family on new member / album
  photo / link request (`GET /notifications`, mark read).
- **Offline sync**: every change is queued (persisted) and shown on
  the dashboard sync card (pending count, last synced, conflicts).
  Sync merges last-write-wins per member/album with tombstones for
  deletes and photo union, then pushes (`POST /trees/:id/sync`,
  `GET /trees/:id/full`); offline album photos upload on sync.
  Failures keep the queue for retry.
- API client (`lib/services/api_client.dart`, `http` package): base URL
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


## Profile photos and tree connectors

- Upload a real profile photo from gallery, camera, or web file picker in
  the member form / member detail; square-crop with drag + zoom, compressed
  to a 512x512 JPEG. Photos show in tree nodes, member lists, home avatar
  stack and profile detail, with initials as fallback.
- Offline, the compressed photo is stored locally as a data URI. With a
  backend + token configured it uploads to
  `POST /trees/:treeId/members/:memberId/photo` (auth, editor role,
  JPEG/PNG/WebP magic-byte + 1.5 MB validation) and is served from
  `GET /trees/:treeId/members/:memberId/photos/:photoId` by unguessable id.
- Tree connectors use a family-bus layout: gold spouse link between card
  edges, then one orthogonal drop from the couple midpoint to a shared
  horizontal bus, with straight arrow-headed drops into each child.
  Generation labels and a legend explain the lines; the tree fits the
  screen width on open.

## Dashboard and family map

- Premium dashboard home: hero stats (members, generations, cities),
  quick actions, living-map preview, upcoming reminders, profile
  completeness and family members.
- Where relatives live: each member has a living city + country and an
  opt-in "Show on family map" switch (off by default). Exact addresses
  are never stored; pins sit on the city centre from a built-in
  gazetteer (~110 Pakistan + diaspora cities), clustered per city with
  a list underneath. Unknown cities still list, just without a pin.
- Backend: `living_city` / `living_country` / `show_on_map` member
  fields, viewer masking of non-opted-in cities, and
  `GET /trees/:treeId/locations` (city clusters + hidden count).

## Family events (event-wise albums)

- Create an event (wedding, birthday, gathering, reunion, religious,
  other) with date/time, place, description and host; invite the whole
  family or pick members. Event list (upcoming/past) plus a month
  calendar view with event dots.
- RSVP going / maybe / can't go per member, with counts and guest chips.
- Each event has its own album: relatives upload **images and videos**,
  everyone in the family can view (video player) and download/share.
  Uploads work offline (data URIs queued) and sync to the backend.
- Notifications: new event, event media, RSVP activity and upcoming
  event reminders inside the user's lead window (settings toggle).
- Backend: `family_events` / `event_media` / `event_rsvps` tables,
  CRUD + RSVP + media upload/download endpoints (image/video magic-byte
  validation, 25 MB cap), events included in full-tree fetch and in
  offline sync merge (media + RSVP union, tombstones).
