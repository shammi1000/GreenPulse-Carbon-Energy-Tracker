# GreenPulse — Carbon & Energy Tracker

![GreenPulse logo](assets/images/branding/greenpulse_logo.svg)

A **ClimateTech / Green Software** demo app built in **Flutter + Dart** that helps you track **energy usage** and estimate **carbon footprint (kgCO₂e)** across everyday activities (electricity, transport, cloud compute, devices).

---

## Screens (UI)

| Dashboard | Add Entry |
|---|---|
| ![Dashboard](assets/images/screenshots/dashboard.svg) | ![Add Entry](assets/images/screenshots/add_entry.svg) |

| Activity Log | Insights |
|---|---|
| ![Log](assets/images/screenshots/log.svg) | ![Insights](assets/images/screenshots/insights.svg) |

| Settings |
|---|
| ![Settings](assets/images/screenshots/settings.svg) |

> These are lightweight **SVG placeholder screenshots** included inside the repo so the README always displays images.

---

## Features

- **Dashboard**: headline metrics (total carbon + energy tracked) and quick “micro-actions”.
- **Add Entry**: choose category + enter amount; shows **instant CO₂ estimate**.
- **Activity Log**: list of entries with **swipe-to-delete**.
- **Insights**: category breakdown + “green software checks” checklist.
- **Settings**: theme mode switch + local data clear.

---

## Data model

Each entry stores:

- `category`: electricity / gas / transport / cloud / device
- `amount`: **kWh**, **km**, or **hours** (depending on category)
- `carbonKg`: estimated **kgCO₂e**
- `note`: optional

Local persistence uses `shared_preferences` (simple demo storage).

---

## Emission factors (demo)

This project intentionally uses **simplified default emission factors** (see `lib/core/constants/app_constants.dart`).

If you want real reporting, replace these with **region-specific audited factors** (and consider handling Scope 1/2/3 properly).

---

## Run locally

1) Install Flutter (stable) and verify:

```bash
flutter doctor
```

2) Unzip the project and `cd` into it:

```bash
cd greenpulse
```

3) Generate platform folders (because this zip keeps the template lightweight):

```bash
flutter create .
```

4) Get packages:

```bash
flutter pub get
```

5) Run:

```bash
flutter run
```

---

## Project structure

```text
lib/
  core/
    constants/
    theme/
    utils/
  data/
    models/
    repositories/
  features/
    add/
    dashboard/
    goals/
    insights/
    log/
    settings/
  state/
  widgets/
assets/images/
  branding/
  screenshots/
```

---

## Notes

- This is a **UI/UX + architecture starter** for Green Software apps.
- The “Insights” charts are intentionally light (no external chart package).

---

## License

MIT — see [LICENSE](LICENSE)
