# Dawa Today (دوا تودي)

A Flutter app for looking up medicine prices and cheaper alternatives in the Egyptian pharmacy market — by search, by barcode, or by pointing your camera at a prescription.

## Features

- **Drug search** — search by trade name or active ingredient and get price, form, company, uses and description.
- **Economic alternatives** — for any drug, list alternatives with the same active ingredient so you can compare prices.
- **Barcode scanner** — scan a medicine box with the camera (`mobile_scanner`) to jump straight to its details.
- **Prescription OCR** — take or pick a photo of a handwritten/printed prescription; on-device ML Kit text recognition extracts the drug names and looks each one up.
- **Categories** — browse curated categories (vitamins, cold & flu, colon, muscle relaxants, vitamin D, prostate, bloating & gases, focus, and more) in both English and Arabic.
- **Favorites** — save drugs locally in SQLite and browse them offline.
- **Price history flags** — old vs. current price is surfaced so price hikes are visible.
- **Share** — share a drug's details and price out of the app.

## Screens

| Screen | File |
| --- | --- |
| Home (categories, search entry, AI banner) | `lib/screens/home.dart` |
| Search results | `lib/screens/search.dart` |
| Drug details + alternatives | `lib/screens/details.dart` |
| Barcode scanner | `lib/screens/scanner.dart` |
| Prescription OCR | `lib/screens/ocr.dart` |
| Favorites | `lib/screens/favorites.dart` |

## Architecture

```
lib/
├── apis/          # HTTP data sources (drug search, alternatives, image lookup)
├── blocs/         # Cubits + states (products, scan)
├── components/    # Reusable widgets (cards, skeletons, dialogs, snackbars)
├── enums/         # Categories and dosage forms
├── models/        # Product / drug model
├── screens/       # Page-level widgets
├── services/      # OCR pipeline, time handling, platform overrides
└── src/           # App shell: colors, assets, SQLite DB, navigator, presets
```

State management is **Cubit (flutter_bloc)**. Persistence is **sqflite** for favorites plus **shared_preferences / flutter_secure_storage** for lightweight and sensitive values. Networking is plain **http** against the public `dwaprices.com` endpoints, with **cached_network_image** for images.

## Getting started

Requirements: Flutter with Dart SDK `^3.8.1`.

```bash
flutter pub get
```

```bash
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

### Permissions

Android requires camera access for the barcode scanner and gallery/camera access for prescription OCR. These are declared in `android/app/src/main/AndroidManifest.xml`; on first use the app requests them at runtime.

## Tech stack

`flutter_bloc` · `sqflite` · `http` · `mobile_scanner` · `google_mlkit_text_recognition` · `image_picker` · `cached_network_image` · `shared_preferences` · `flutter_secure_storage` · `share_plus` · `url_launcher` · `lottie` · `font_awesome_flutter` · `intl`

## Disclaimer

Dawa Today is an informational price-comparison tool. Prices come from a third-party public source and may be out of date. It is **not** medical advice — always consult a pharmacist or physician before taking, substituting, or stopping any medication.

## Contributors

- [@gassermostafa](https://github.com/gassermostafa)
