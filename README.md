# Online Kabadiwala (Flutter + Supabase)

Android app for the scrap-trading marketplace "Online Kabadiwala". It is the mobile version of the web
project (Express + MongoDB) and keeps its features and green/lime look.
Made for the Mobile Application Development course: plain `StatefulWidget` + `setState()`,
Supabase (Auth, PostgreSQL, Storage, RLS), `image_picker`, `google_maps_flutter`, `geocoding`, `shared_preferences`.

## What the app does

| Role | Main features |
|---|---|
| Household / Business seller | Register, list scrap (materials, weights, **photos from camera/gallery**, **map pin**), see sealed bids, accept one, track pickup, approve payment, rate the collector, chat, raise dispute, wallet, sales history. Business only: **weekly repeat pickups**. |
| Collector (needs admin approval) | Browse open listings (list + map, material filter), place/change/withdraw a sealed bid, jobs with exact address, "on the way" / "arrived" / enter weights, chat, wallet, pickups and ratings. |
| Admin | Approve/reject users, add money to wallets, set market rates, resolve disputes (pay seller or cancel), analytics, all listings, all payments, activity log. |
| Everyone | Login, register, **forgot / reset password (6 digit email code)**, notifications, market rates, profile, About / How it works / Contact. |

Navigation: `BottomNavigationBar` for the main pages of each role, `Drawer` for the secondary pages.

## Setup (once)

1. **Flutter**: `flutter doctor` must show the Android toolchain as OK (it does on this PC).
2. **Supabase project**: create one at https://supabase.com (free).
3. **Database**: Supabase Dashboard -> SQL Editor -> New query -> paste all of `supabase/schema.sql` -> Run.
   It creates tables, relations, Row Level Security policies, the RPC functions (atomic payments), the
   `listing-photos` storage bucket + policies and starter market rates.
4. **Auth settings** (Dashboard -> Authentication):
   - Sign In / Providers -> Email: for easy testing turn **"Confirm email" OFF** (if it stays ON the user must
     click the email link before the first login; the app tells them so).
   - Email Templates -> **Reset Password**: make sure the message contains the code, e.g.
     `Your code is {{ .Token }}` (the app asks for this 6 digit code).
5. **Keys**: Dashboard -> Project Settings -> API. Copy **Project URL** and the **anon / publishable key** into
   `lib/config/app_config.dart`. Never use the `service_role` key in the app.
6. **Google Maps key** (for the map pin picker and maps): create an Android key in Google Cloud Console
   (Maps SDK for Android enabled) and put it in `android/app/src/main/AndroidManifest.xml`
   instead of `YOUR_GOOGLE_MAPS_API_KEY`. Without a valid key the map area stays blank (everything else works).
7. **First admin**: register normally in the app, then run in the SQL Editor (replace the email):
   ```sql
   alter table profiles disable trigger protect_profile_trg;
   update profiles set role = 'admin', verification_status = 'approved' where email = 'you@example.com';
   alter table profiles enable trigger protect_profile_trg;
   ```
8. Run: `flutter pub get`, then `flutter run` (device/emulator) or `flutter build apk --debug`.

### How to try the whole flow (needs 3 accounts)
1. Register a household seller, a collector and (via SQL above) an admin.
2. Admin: Users -> approve the collector -> "Add money" to the collector wallet (payments are paid from it).
3. Seller: New -> pick materials, photos, pin -> Publish.
4. Collector: Browse -> open the listing -> Place a bid.
5. Seller: open the listing -> View bids -> Accept.
6. Collector: Jobs -> on the way -> arrived -> Enter weights.
7. Seller: Wallet -> Approve payment (or Dispute) -> rate the collector.

## Project structure (what to explain in the viva)

```
lib/
  main.dart                 start: Supabase.initialize + AuthGate (login or role home)
  config/app_config.dart    Supabase URL / anon key / bucket name (the only place for settings)
  theme/app_theme.dart      colours from the website + ThemeData
  utils/format.dart         money(), kg(), dates, material and status names
  models/                   simple classes with fromMap(): app_user, listing, bid, wallet, misc_models
  services/                 one small file per area, all Supabase calls live here
  widgets/                  reusable pieces (state views, cards, dialogs, drawer, photo gallery, form parts)
  screens/
    auth/                   welcome, login, register, forgot + reset password
    seller/                 home (bottom nav), dashboard, my listings, new listing, bids, history, schedules
    collector/              home (bottom nav), browse (list+map), my bids, place bid, jobs, earnings/ratings
    admin/                  home (bottom nav), hub, users, rates, disputes, analytics, listings, payments, activity
    common/                 listing detail, chat, wallet, notifications, profile, rates, info, map picker
supabase/schema.sql         tables + RLS + RPC functions + storage (run once)
docs/ANALYSIS.md            feature comparison of the 3 sources, data model, restored picture features
test/                       unit tests (format, models) and widget tests (login/register validation)
```

## Important design points
- **Security**: the app only has the anon key. Row Level Security decides who can read/write what
  (e.g. a collector can read only their own bid; the exact address is readable only by the seller, the chosen
  collector and admin).
- **Atomic money moves**: accept bid, weigh, payment, withdraw, dispute resolve are Postgres functions
  (`accept_bid`, `submit_weights`, `approve_payout`, `resolve_dispute` ...). Each runs as one transaction,
  and wallet balance = sum of the `wallet_ledger` table.
- **Photos**: `image_picker` -> `Supabase Storage` bucket `listing-photos` (path `<user id>/<listing id>/...`),
  rows in `listing_photos`, shown with `Image.network` and a swipe viewer.
- **Weekly pickups**: a business creates a schedule; when the seller opens the app on that weekday the function
  `create_recurring_listings()` creates the listing (no server cron needed). Open listings expire through
  `expire_listings()` which the app calls whenever a list opens.
- **SharedPreferences** only stores the "remember email" text and the "welcome slides seen" flag.

## Install on your phone (APK)
1. Build: `flutter build apk --release` -> `build/app/outputs/flutter-apk/app-release.apk`.
2. Send the APK to the phone (WhatsApp / Drive / USB cable), tap it, allow "Install unknown apps" for that app, install.
3. Open **Online Kabadiwala** (green logo icon), register or log in.
The Supabase URL/key are compiled into the APK, so fill `lib/config/app_config.dart` **before** building.
