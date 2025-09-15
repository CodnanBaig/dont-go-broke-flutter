# Don't Go Broke (FuelWallet)

> Status: Actively in development. APIs, data models, and UI may change.

A Flutter app for tracking expenses, budgets, and financial insights. Built with Provider for state management, Supabase-ready services, and responsive UI using Sizer.

## 📋 Prerequisites

- Flutter SDK (Dart SDK included) — see `environment` in `pubspec.yaml`
- Xcode (iOS) and/or Android SDK (Android)
- VS Code/Cursor with Flutter extension

## 🧱 Tech Overview

- **State management**: Provider (`lib/providers/`)
- **Routing**: `lib/routes/app_routes.dart`
- **Theming**: `lib/theme/app_theme.dart`
- **Responsive UI**: `sizer`
- **Auth/Backend**: Supabase client scaffolding in `lib/services/supabase_service.dart`
- **Local data**: `lib/data/` (models, repositories, database helpers)

## 🛠️ Setup & Run

1) Install dependencies
```bash
flutter pub get
```

2) Optional: configure Supabase via dart-define (overrides defaults in code)
```bash
# Example: supply at run time
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-id.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key

# For builds
flutter build ios \
  --dart-define=SUPABASE_URL=https://your-project-id.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

3) Run the app
```bash
flutter run
```

Refer to `SUPABASE_SETUP.md` for end‑to‑end backend setup. The repository includes an `env.json` for local configuration reference, but runtime reads use `--dart-define` via `String.fromEnvironment` in `SupabaseService`.

## 📁 Project Structure

```
lib/
├── core/
│   └── app_export.dart
├── data/
│   ├── database/
│   ├── models/
│   └── repositories/
├── presentation/
│   ├── add_expense/
│   ├── auth/
│   ├── budget/
│   ├── dashboard/
│   ├── expense_history/
│   ├── financial_insights/
│   ├── onboarding_flow/
│   └── widgets/
├── providers/
├── routes/
├── services/
├── theme/
└── main.dart
```

Assets are served from `assets/` and `assets/images/` as configured in `pubspec.yaml`.

## 🚏 Routes

Update and discover routes in `lib/routes/app_routes.dart`. Example initial routes include `splash`, `login`, `register`, `dashboard`, `expenseHistory`, `addExpense`, `financialInsights`, `smsDemo`, `budgetList`, and `budgetCreation`.

## 🎨 Theming & Responsive UI

- Centralized light/dark themes in `lib/theme/app_theme.dart`
- Use Sizer for screen‑relative sizing (e.g., `50.w`, `20.h`)

## 🔐 Environment & Secrets

- Place environment‑specific values in your local environment; do not commit secrets
- For runtime, pass values with `--dart-define` as shown above
- See `env.json` for structure and `SUPABASE_SETUP.md` for guidance

## 🧪 Testing

See `TESTING_GUIDE.md` for structure, tools, and commands. Quick start:
```bash
flutter test
flutter test --coverage
```

## 🖼️ Screenshots

Yes — you can attach screenshots in this repo and display them here.

Recommended placement:
- Add images to `assets/images/screenshots/`
- Filenames like `dashboard.png`, `add_expense_ios.jpg`, etc.

Embed in this README using relative paths:
```markdown
![Dashboard](assets/images/screenshots/dashboard.png)
![Add Expense](assets/images/screenshots/add_expense.png)
```

Use inside the app with:
```dart
Image.asset('assets/images/screenshots/dashboard.png')
```

Note: `pubspec.yaml` already includes `assets/images/`, so any files under `assets/images/` (including subfolders like `screenshots/`) will be available without further changes.

## 🧰 Development Workflow

- Format: `flutter format lib/`
- Analyze: `flutter analyze`
- Run tests: `flutter test`
- Build: `flutter build ios | flutter build android | flutter build web`
- Clean: `flutter clean && flutter pub get`

Follow the project conventions in `.cursor/rules/` and the architecture in `lib/`.

## 📦 Deployment

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 🙏 Acknowledgments

- Powered by Flutter & Dart
- State management by Provider
- Supabase client via `supabase_flutter`
