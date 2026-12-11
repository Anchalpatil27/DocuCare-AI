# Wellnest Flutter Web

This Flutter Web app recreates the Wellnest healthcare-companion demo. The original Next.js app remains in the parent folder as a reference while the Flutter version is developed.

## Requirements

- Flutter 3.47 or newer
- Dart 3.13 or newer
- Chrome or Edge for local web testing

From the repository root, enter the Flutter app folder and run:

```powershell
Set-Location .\flutter_app
flutter pub get
flutter run -d chrome
```

To make a production web build:

```powershell
flutter build web
```

## Demo features

- Responsive overview, health, documents, appointments, assistant, and privacy views.
- Add appointment reminders in in-memory app state.
- Pick `.txt` and `.pdf` files up to 5 MB. Text files get a short, local excerpt; PDF text is not extracted.
- Browser speech recognition and speech output where supported.
- Assistant replies are deterministic demo text, not an AI model or medical guidance.
- Reset sample and user-added state from the privacy view.

## Health-data warning

This is a demo, not a production healthcare service. Do not enter real patient information or upload actual records. There is no authentication, backend, database, persistence, encryption-at-rest, audit logging, clinical AI, or compliance review. Appointment entries, chat, and document previews stay in memory and disappear when the page is refreshed or closed. File contents are read locally and are not uploaded.
