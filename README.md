<p align="center">
  <img src="branding/friends-laundry-icon.png" alt="Friends Laundry logo" width="128">
</p>

<h1 align="center">Friends Laundry</h1>

<p align="center">Book laundry, ironing and dry cleaning from trusted shops near you, with free pickup and doorstep delivery.</p>

## Screens & flows

- **Onboarding:** splash, a 3-step intro, sign in, sign up with OTP, forgot password, location prompt
- **Home:** location header, search and filters, exclusive offers carousel, categories, popular providers, live order card, how it works, nearby laundries
- **Explore:** category filter, sort (recommended / top rated / nearest / price), rating, offers and express filters, search with recent searches
- **Laundry details:** photo gallery, Save % badge, rating, About / Services / Gallery / Reviews tabs, manager contact, Book Now
- **Cart & checkout:** quantity steppers, one shop per cart, promo codes, pickup date and time slot, standard or express delivery, address and payment pickers, notes, price summary, order placed
- **Orders:** active and history tabs, live tracking timeline, delivery partner card, cancel, reorder, rate and review
- **Profile:** edit profile, saved addresses, payment methods, offers and coupons, notifications, settings, help center with FAQ, log out

The UI runs on local sample data (`lib/data/store.dart`). There is no backend yet.

## Run

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
├── main.dart              app entry
├── theme.dart             colours, Plus Jakarta Sans type, app theme
├── data/                  models + sample data and app state
├── widgets/common.dart    buttons, cards, steppers, empty states…
└── screens/               onboarding, auth, shell, home, explore, favorites,
                           provider_detail, cart, orders, profile
branding/build_icons.py    regenerates every app icon from one SVG
```

## Play Store

The package is `com.kasbills.kasbill`, the app targets Android 16 (API 36), and the signing
config and `google-services.json` are unchanged. Release signing reads `android/key.properties`,
which is not committed. Bump `version` in `pubspec.yaml` for each release.
