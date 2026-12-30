# Competitor research (2026-12-30)

Sources checked via web search of Play Store / App Store listings and
comparison pages (Ancestry, MyHeritage, FamilySearch, Geni, Findmypast,
Family Echo, Kunbaa, Folklore, Unser Stammbaum, Family Tapestry).

| App | Strength | Gap we exploit |
|---|---|---|
| Ancestry | Billions of records, hints, DNA | Paid records, US-centric, one researcher at a time |
| MyHeritage | Smart Matching / Record Matching / Instant Discoveries, photo tools, many languages | Free tree capped at 250 people, confirming matches needs subscription |
| FamilySearch | Free, one shared world tree, Family Group Trees for living relatives | Deceased profiles publicly editable by anyone; living people private |
| Geni | World Family Tree, merging duplicates, cousin collaboration | Duplicates/unsourced data; living private, >150y public |
| Findmypast | British/Irish records | Regional, paid |
| Family Echo | Quick printable chart, GEDCOM | Basic, no matching |
| Kunbaa / Folklore / Unser Stammbaum | Private living-family tree, invite by link/**family code**, roles, suggestions inbox | No common-ancestor matching across families |

## What we built from this (phase 2)
- **Family invite code** `FTB-XXXX-XXXX` (Unser Stammbaum pattern): owner
  generates/shares, relative joins and **binds their profile** (claim an
  existing member or create one). Backend stores only the code hash, with
  role (viewer/editor), expiry, max uses and revoke.
- **Relative recommendations** (MyHeritage Smart Matching pattern, free):
  possible-same-person + **common-ancestor** detection — e.g. the father of
  his grandfather and mine are the same person — scored by name (titles like
  Haji/Muhammad ignored), birth/death years, gender, shared ancestor names
  and spouse name. Works offline between local/imported trees and online
  against discoverable families.
- **Link/merge requests** (Geni pattern): request to link two profiles,
  target family owner accepts/rejects; accepted links are recorded.
- **Privacy** (Ancestry/FamilySearch pattern): families are private by
  default, discoverable is opt-in, living people are hidden from matching
  and masked for viewers.
- **GEDCOM 5.5.1 export** (every competitor supports it) for interchange
  with Ancestry/MyHeritage/FamilySearch.
- **Relationship/cousin calculator** and roles (viewer/editor/owner) already
  present from v1 sharing.

Not built (needs paid data/partnerships): historical record collections,
DNA matching, photo colourisation.
