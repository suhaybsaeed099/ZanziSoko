# ZanziSoko

A hyper-local cross-platform mobile marketplace built with **Dart & Flutter** connecting buyers and sellers across **Unguja and Pemba, Zanzibar**.

## Key Features
- **First-Time Onboarding & Auth**: Sign in with **Full Name, Address, and Phone Number** or **Continue with Google** before entering the marketplace.
- **Zanzibar-Focused Discovery**: Filter listings by **Island** (Unguja / Pemba), **District** (Mjini, Magharibi A/B, Chukwani, Bububu, Paje, Chake Chake, Wete, etc.), **Category**, and keyword search.
- **Bilingual Interface**: Instant **English & Swahili** (`EN` / `SW`) language switching via `flutter_localizations`.
- **Zanzibar Flag Theme (Light & Dark Mode)**: Styled with Ocean Blue (`#00A3DD`), Deep Charcoal (`#111827`), Clove Green (`#1EB53A`), and Gold (`#FCD116`) accents, with a sun/moon theme toggle.
- **Post an Ad**: Structured form with dual-currency pricing (`TZS` / `USD`), condition (`New` / `Used`), and up to 5 on-device compressed photos.
- **Direct Contact & Maps**: One-tap **WhatsApp** and **Call Seller** actions, **OpenStreetMap** (`flutter_map`) property pins, and **Report Listing** safety controls.

## Getting Started
```bash
flutter pub get
flutter gen-l10n
flutter test
flutter run -d chrome   # or: flutter run -d linux / flutter run
```
