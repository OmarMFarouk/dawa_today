<div align="center">

# Dawa Today &nbsp;·&nbsp; الدواء اليوم

**Egyptian drug prices, cheaper alternatives, barcode and prescription scanning. Offline-first, bilingual, no sign-up.**

Flutter · Android · English / العربية (RTL) · No ads · No accounts

</div>

---

## Overview

Dawa Today is a reference app for the Egyptian pharmacy market. Look up any drug's price, find a cheaper alternative with the same active ingredient, scan a box barcode, or photograph a prescription and get every drug and price back in one list.

The full catalogue ships inside the app (27,700+ drugs), so search works instantly and with no connection. An optional, never-forced update check keeps prices current.

## Screenshots

| | | | |
|:-:|:-:|:-:|:-:|
| <img src="store/out/en_shot1.png" width="180"> | <img src="store/out/en_shot2.png" width="180"> | <img src="store/out/en_shot3.png" width="180"> | <img src="store/out/en_shot4.png" width="180"> |
| <img src="store/out/ar_shot1.png" width="180"> | <img src="store/out/ar_shot2.png" width="180"> | <img src="store/out/ar_shot3.png" width="180"> | <img src="store/out/ar_shot4.png" width="180"> |

## Features

- **Search** by trade name, Arabic name or active ingredient, with price, old price, company, uses and dosage form.
- **Cheaper alternatives** for any drug (same active ingredient), sorted so savings are obvious.
- **Barcode scanner** for medicine boxes (`mobile_scanner`).
- **Prescription scanner**: on-device ML Kit text recognition extracts drug names and looks each one up. Photos never leave the phone.
- **Compare and savings tools** to weigh several drugs or a whole basket against cheaper options.
- **Saved drugs** and recent searches, stored locally.
- **Catalogue updates you control**: a header chip appears when a newer catalogue is published; download it, skip it, or switch on auto-download in Settings (off by default).
- **Arabic and English** with full right-to-left layout, light and dark themes, adjustable text size.
- **Private by design**: no accounts, no ads, no analytics.

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter (Dart `^3.8.1`) |
| State | Cubit (`flutter_bloc`), `get_it` for dependency injection |
| Local data | `sqflite` (bundled catalogue, saved drugs, cache), `shared_preferences` |
| Scanning | `mobile_scanner` (barcodes), `google_mlkit_text_recognition` (OCR) |
| Localisation | `easy_localization` (English sentence as key, Arabic JSON) |
| Networking | `http` with stale-while-revalidate caching |

## Architecture

```
lib/
├── app/        # Composition root (DI), app shell, routing
├── core/       # Theme tokens/palette, formatters, haptics, connectivity
├── data/
│   ├── local/    # Catalogue (SQLite), app database
│   ├── models/   # Product, categories, forms, scan records
│   ├── remote/   # Live drug API client
│   └── repos/    # Drug, library and settings repositories
├── features/   # home, search, details, scan, saved, tools, settings, share, onboarding
└── shared/     # Reusable widgets
```

Each feature owns its screens and Cubit. Repositories hide where data comes from: search answers from the live API when reachable and falls back to the bundled catalogue otherwise.

## Data and updates

- `assets/data/catalog_v1.db.gz` is the bundled catalogue (gzipped SQLite, about 5 MB). It is unpacked once on first launch.
- A catalogue is versioned `1.0.n`. The bundled one is `1.0.0`.
- `tools/server_update.py` is a dependency-free Python script meant to run nightly (cron). It crawls the source API, merges new prices and drugs into the master database, and publishes `catalog.db.gz` plus a small `version.json`. It only bumps the version when something actually changed and refuses to publish an incomplete crawl.
- The app checks `version.json` at most once a day. Nothing downloads unless the user taps **Download** or enables auto-download.

## Getting started

Requirements: Flutter with Dart SDK `^3.8.1`, and an Android device or emulator.

```bash
flutter pub get
flutter run
```

The app opens with the full offline catalogue; no keys or configuration are needed for debug builds.

Run the tests:

```bash
flutter test
```

### Release build

Release builds are signed with your own upload key. Create `android/key.properties` (git-ignored) with:

```properties
storePassword=...
keyPassword=...
keyAlias=...
storeFile=../app/upload-keystore.jks
```

then:

```bash
flutter build appbundle --release
```

Never commit the keystore or `key.properties`.

## Privacy

No accounts, no ads and no analytics. Prescription photos are processed on the device. The live search sends the text you type to a drug-data provider, as any website would see your IP address. See the [privacy policy](https://barmajha.com/projects/dawa-today/privacy).

## Disclaimer

Dawa Today is a price and reference tool. It does not diagnose or recommend treatment and is not a substitute for a doctor or pharmacist. Prices follow public listings and may differ from the pharmacy's. Drug data belongs to its respective sources.

---

<div align="center">

Built by [Barmajha](https://barmajha.com)

</div>
