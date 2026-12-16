# App name — shortlist and decision record

Status: **decided (2026-12-15)**. The app ships as **Recreatium**; this file keeps the
shortlist, the evaluation and what the rename touched.

Last updated: 2026-12-16.

## Current decision

**Recreatium** — a coined brand blending *recreation* / Catalan *recreatiu* with the
*compendium* ending (`-ium`). It reads as a personal leisure space or collection: the place where
someone keeps the games and books they enjoy. Nothing had shipped, so the identifiers moved with
the name:

- App name / `CFBundleDisplayName` / `PRODUCT_NAME`: **Recreatium**
- Bundle id: **`app.ovilaro.recreatium`**
- Test bundles: `app.ovilaro.recreatium.tests` / `.uitests`
- Suggested App Store subtitle: **Games & books collection**

Internal Xcode names (`Mosaic.xcodeproj`, the `Mosaic`/`MosaicTests`/`MosaicUITests` targets and
`MosaicCore`) keep their historical names, as after the 2026-12-14 rename.

## Criteria

1. Pronounceable and spellable in Catalan, Spanish and English.
2. Fits a collection tracker for books **and** games (and, later, TV, films and board games —
   the app already has ribbon glyphs for those).
3. Does not collide with an existing app on the App Store, and leaves a clean bundle id
   (`app.ovilaro.<name>`).
4. Short, and does not sound like something else in English.
5. Says **collection** and/or **leisure** — the criterion that emerged during the 2026-12-15
   session and led to Recreatium.

## Why Recreatium

- *Recreation* covers games, books and leisure more broadly than *entertainment*, and the
  Latin-looking `-ium` ending carries the collection/compendium idea.
- It can be explained as **the personal leisure space/collection of someone** — a space for the
  games and books a person keeps and enjoys.
- **Mostrari** was rejected for sounding like a shop display window, **Aplec** for the Lleida
  *Aplec del Caragol* association, and **Replec** / **Garba** / **Ludensia** for weak or
  lopsided meaning.
- **Otiotheca** was checked and rejected for colliding with *ootheca* (the egg case of mantises
  and cockroaches).
- **Entertendium** was applied earlier on 2026-12-15 as a blend of *compendium* and
  *entertainment*, then replaced by Recreatium the same day because entertainment is narrower
  than leisure and misses the “collection” side.

## Top picks (before the final pick)

| Rank | Name | Why | Watch out for |
|---|---|---|---|
| 1 | **Mostrari** | Catalan for the book where samples are shown — literally a catalogue of covers. Clear sound (mos-TRA-ri), distinctive, nothing found on the App Store. | Catalan-only meaning outside Catalonia; close to Spanish *muestrario*. Use a subtitle to explain it. |
| 2 | **Garba** | Catalan for a sheaf (a handful of things gathered); Italian for grace/charm. Five letters; no app with that name found on the App Store. | Search results point at the Gujarati dance; and it pairs confusingly with **Garbuix** (jumble), so if Garba wins, Garbuix is out. |
| 3 | **Ludensia** | Invented, international sound ("land of play"); works in Catalan, Spanish, Italian and English. | Ties the name to play only, and dozens of `lud-` derivatives were generated alongside it. |

## Candidates (10, shortlist before the final pick)

| Name | Notes |
|---|---|
| JustLude | Former name (2026-12-14 to 2026-12-15). "Lude" reads as *quaalude* (sedative slang) in English and promises games only. Replaced. |
| Ludensia | Runner-up; see above. |
| Mestall | Opaque; close to *metall* / *mestral*. |
| Assortit | Descriptive ("assorted") but sounds like a shop; hard to own. |
| Replec | Catalan for fold/pleat; meaning is not obvious. |
| Garba | Runner-up; see above. |
| Mostrari | Top pick; see above. |
| Spectia | Invented from Latin *spectare*; generic. |
| Musiva | Good idea (from Latin *opus musivum*, the root of "mosaic"), but the App Store already has Musiva apps (music/AI song generator). Drop. |
| Garbuix | Playful but means jumble/mess — the opposite of what the app does. |

## Other names considered (2026-12-15)

- **Entertendium** — *compendium* + *entertainment*; briefly chosen, then replaced.
- **Otiolecta / Otiotheca / Otipendium** — *otium* + collection/compendium; Otiotheca collides
  with *ootheca*.
- **Leisurpendium / Leisurlectio** — *leisure* + compendium/collectio.
- **Recull / Aplec** — Catalan collection words; Aplec has the Lleida festival association.

## Not discarded yet (47)

Ludest, Ludora, Ludexa, Ludalia, Ludiva, Ludoria, Ludimix, Ludecull, Ludaplec, Ludreplec,
Ludestall, Ludivo, Ludimo, Ludens, Miscel, Amalgama, Trama, Floret, Tessera, Tessella,
Arreplec, Recull, Aplec, Miscelània, Spectora, Spectarium, Videns, Vidora, Spectio, Spectiva,
Luspect, Ociac, Mooci, Mocio, Mosoci, Mosaik, Mosaiq, Otiari, Otiarium, Motiarium, Reptium,
Replium, Otipec, Reotium, Reptia, Otiplex, Repletium.

Before the final pick, none was preferred over the top three. **Tessera** and **Tessella** are
crowded on the App Store (multiple habit, puzzle, card and travel apps named Tessera). **Aplec**
(a gathering) was kept as a Catalan fallback until the Lleida association ruled it out.

## Discarded (32)

Mosaic (name taken), Otium, Ludarium, Ludiverse, Collectio, Mosaia, Keepshelf, Mossery, Calaix,
Tasta, Tria, Tresor, Viatge, Passatemps, Esbarjo, Lleure, Florilegi, Antologia, Amàs, Trencall,
Ludoteca, Ludjust, Justlud, Justludi, Juslud, Ludjusta, Justludo, Justludens, Specta, Vide,
Inspice, Respice.

## Availability checks done

Searched on 2026-12-15 (App Store web results):

- **Tessera** — taken (several apps).
- **Musiva** — taken (music / AI song generator apps).
- **Mostrari** — no app found.
- **Garba** — no app found with that name.

For the earlier shortlist, bundle id and domain availability were not checked.

### Recreatium checks (2026-12-15)

- **App Store:** iTunes Search API returned no app with the exact name.
- **Google Play:** not checked yet.
- **Web search:** no exact matches.
- **Domains:** `recreatium.com` had no WHOIS match; `.app`, `.io`, `.es` and `.cat` did not
  resolve. The domain has not been registered yet.
- **Trademarks:** TMview returned no rows for a trademark name containing Recreatium; TMview is
  not an official register and no legal clearance has been done.

### Entertendium checks (earlier, 2026-12-15)

- App Store: no exact name; Google Play: owner check clear; web: no exact matches; domains:
  `entertendium.com` unregistered and other TLDs without DNS.

## Rename record (decided 2026-12-15; commit `2f784f6` on 2026-12-16)

1. `ios/project.yml`: `CFBundleDisplayName` and `PRODUCT_NAME` set to Recreatium; test bundle
   ids set to `app.ovilaro.recreatium.tests` / `.uitests`, and `TEST_HOST` points at
   `Recreatium.app/Recreatium`. `ios/Signing.xcconfig` sets
   `PRODUCT_BUNDLE_IDENTIFIER = app.ovilaro.recreatium`. App tests import the `Recreatium`
   module.
2. `xcodegen generate` regenerated the project and `Info.plist`; the contract verifier, fast lane,
   no-signing build and device suite (60 unit + 10 UI) were green (see `docs/STATUS.md`).
3. `AGENTS.md`, `README.md`, `docs/**`, `site/**`, the logger subsystems, user-visible strings,
   the export filename, the hosted privacy URL and the Open Library user agent all use
   Recreatium. The GitHub repository and Pages site are `ovilaro/recreatium`, with its
   description, homepage and `origin` remote updated; the privacy URL resolves.
4. `assets/icon/svg/recreatium-*.svg` renamed from the previous `justlude-*` names; the icon
   artwork has no text, so only the filenames and prose changed.
5. App Store Connect: the record was created on 16 December — display name Recreatium, bundle
   ID `app.ovilaro.recreatium`, SKU `ovilaro-recreatium-ios`, subtitle "Games & books
   collection"; build 0.1.0 (1) shipped on public TestFlight on 16 December (approved by
   Beta App Review; expires around 2027-03-16).
6. This dated entry completes the decision record.

## Follow-up

No naming question remains. M1 shipped on 16 December as a public TestFlight beta: 0.1.0 (1)
was approved by Beta App Review and the public link is
<https://testflight.apple.com/join/fTuqdZyM> (expires around 2027-03-16). The next task is M2;
see [`m1-testflight-cut.md`](m1-testflight-cut.md) and [`STATUS.md`](STATUS.md).
