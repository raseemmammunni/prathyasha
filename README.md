# Prathyasha — Kerala Civic Aid & Disaster Coordination

A neutral, Kerala-focused civic aid, disaster management, and volunteer coordination app built with Flutter (Material 3).

## Design System
- **Deep Navy (`#0F2547`)** — trust, headers, navigation accents
- **Emergency Red (`#D32F2F`)** — Blood Requests, Disaster SOS, urgent pills
- **Warm Amber (`#EF6C00`)** — open Food Requests
- **Clean Forest Green (`#2E7D32`)** — verified badges & completed tickets
- **Surface & Background** — `#F5F7FA` scaffold, `#FFFFFF` cards (`16px` radius, `1px` `#E5E9F0` border)
- **Typography** — `Plus Jakarta Sans` via `google_fonts: 8.2.1`
- **Bilingual Ready** — AppBar `EN` / `EN+മല` toggle with Malayalam subtitles

## Structure
```text
lib/
  main.dart
  app_shell.dart
  theme/app_theme.dart
  models/
    help_ticket.dart
    program.dart
    squad.dart
    volunteer_opportunity.dart
  data/mock_data.dart
  widgets/
    action_card.dart
    app_card.dart
    brand_app_bar.dart
    request_modals.dart
    status_pill.dart
    ticket_card.dart
  screens/
    home_screen.dart
    programs_screen.dart
    discover_screen.dart
    squad_screen.dart
```

## Tabs
1. **Need Help** — Live status banner, 3 no-login action cards (*Request Blood*, *Request Food*, *Disaster Rescue SOS*) with interactive bottom-sheet modals, and live nearby requests feed with **Respond** claim flow.
2. **Programs** — Featured **Pothichoru — Hospital Meal Drive** (`VERIFIED • RESERVED PROGRAM`, Youth Brigade schedule & drop table) plus recurring community drives (*Blood Camp Calendar*, *Palliative Medicine Run*, *Evening Porridge Drive*).
3. **Discover** — Filterable volunteer opportunities across Kerala with spots-left progress bars, skill tags, and live **Join Drive / Joined** toggle.
4. **My Squad** — Verified volunteer profile with on-duty toggle, impact stats (*Requests Fulfilled*, *Meals Served*, *Blood Units*), and segmented **My Active Tickets / Squad Roster** view.

## Run & Verify
```bash
flutter pub get
flutter analyze
flutter test
flutter build web
```

> Dependencies strictly use `package:flutter/material.dart` (Material 3) and `google_fonts: 8.2.1` (no `material_ui`).
