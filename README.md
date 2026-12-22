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

## Modes & Navigation
Toggle between **Public Mode** and **Volunteer Mode** from the AppBar pill (`Volunteer Portal` / `Public Mode`).

### Public Mode (Default — 3 bottom tabs)
1. **Get Help** — Live IST date/time + 14-district selector strip, compact IMD alert weather pill, 3 no-login action cards (*Request Blood*, *Request Food*, *Disaster Rescue SOS*), **Today's Free Meal Points** (Youth Brigade's Pothichoru schedule), and live read-only request status tracker.
2. **Alerts & News** — Official IMD/KSDMA color-coded hero district alert banner (`Red` / `Orange` / `Yellow` / `Green`), 5-day forecast strip, 2×2 hazard risk grid (*Flood*, *Landslide*, *Sea / Fisherman*, *Lightning & Wind*) with guidance sheets, interactive **What To Do Next** checklist + toll-free call strip (`112`, `1070`, `1077`, `108`), and official alert bulletins feed.
3. **Emergency Info** — Offline-ready Kerala helplines (`112`, `108`, `1077`, `101`, `100`, `1056`), nearby relief camps/hospitals, and **Join as a Volunteer** registration CTA.

### Volunteer Mode (5 bottom tabs)
1. **Dispatch** — Live ticket feed with filters (`All`, `Blood`, `Food`, `SOS`, `Urgent`), `On Duty` toggle, and `Claim → En Route → Completed` workflow.
2. **Programs & Drives** — Segmented switch combining **Programs** (featured reserved **Youth Brigade — Pothichoru** card & recurring drives) and **Volunteer Drives** (category filter chips & `Join / Joined` toggle).
3. **Chat** — `SquadChatScreen` with 6 channels (`#all-volunteers`, `#blood-alerts`, `#food-dispatch`, `#youth-brigade`, `#white-guard`, `#ideal-relief`), squad badges, quick-share ticket/location chips, and live message input.
4. **Radio (Walkie-Talkie)** — `WalkieTalkieScreen` tactical PTT UI with 4 channels (`CH-1` to `CH-4`), `Online Relay` / `Offline Mesh BLE` preview badge, animated **Hold to Talk** button, **SOS Beacon**, and voice-clip log.
5. **My Squad** — Verified volunteer profile, registration edit sheet, impact stats, active tickets, and squad roster.

## Volunteer Registration
Triggered from Public Mode's **Join as a Volunteer** button or from **My Squad**. Captures full name, phone, district/area, squad (`Youth Brigade`, `White Guard`, `Ideal Relief Wing`, `Independent Volunteer`), blood group + donor availability toggle, and skill tags; demo-verifies immediately and enters Volunteer Mode.

## Run & Verify
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

> Dependencies strictly use `package:flutter/material.dart` (Material 3), `environment.sdk: ^3.10.0`, and `google_fonts: 8.2.1` (no `material_ui`).
