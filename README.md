# FARD (فَرْد)

FARD is a native iOS app: a private space to save the duas you discover during your day and return to them at the times you choose.

It is **not** a public dua library: the duas are the user's own. It also includes the morning and evening adhkar. All data stays on the device: no accounts, no analytics, no backend.

## Project Status

🚧 In development. See [CHANGELOG.md](CHANGELOG.md) for what each version added.

## Technology Stack

- **Language:** Swift
- **UI Framework:** SwiftUI
- **Local Persistence:** SwiftData
- **Architecture:** Lightweight MVVM
- **Minimum Deployment Target:** iOS 17 (iPhone only)
- **Language of the app:** Arabic, right-to-left

## Folder Structure

```
FARD/
  FARDApp.swift      App entry point
  Models/            SwiftData models (from v0.2)
  Views/             SwiftUI screens and small reusable components
  ViewModels/        Screen logic (from v0.2)
  Services/          Tiny helpers, e.g. NotificationService (from v0.4)
  Resources/         Colors, fonts, strings, assets
FARDShared/          Code used by both the app and the share extension
FARDShare/           Share extension: save a text or image from another app
FARDWidget/          Home Screen widget
```

## Design

- Figma (primary): page "Screens" in the FARD Figma file.
- Design prototype canvas: screens that are not in Figma yet.
- All colors and fonts live in `FARD/Resources/Theme/`, so the look can change in one place.
- Dua text uses the **Amiri** font (SIL Open Font License, see `FARD/Resources/Fonts/OFL.txt`). The rest of the UI uses the system font.

## Getting Started

1. Clone this repository.
2. Open `FARD.xcodeproj` in Xcode.
3. Select an iPhone simulator.
4. Build and run (⌘R).

## Versions

| Version | Content |
|---|---|
| v0.1 ✅ | Setup: folders, tokens, RTL, empty tab bar |
| v0.2 ✅ | Dua model, add/edit/delete, library, search, favorites |
| v0.3 ✅ | Image to text (PhotosPicker + Vision) + Review screen |
| v0.4 ✅ | Per-dua reminders + Reminders screen |
| v0.5 ✅ | Today (daily dua), splash, image flow back to writing |
| v0.6 ✅ | Collections for duas |
| v0.7 | Sunnahs written by the user, daily sunnah, reminders, new Home, favorites with a heart |
| v0.8 | Home Screen widget (random duas and sunnahs) |
| v0.9 | Answering-time reminders per dua, last-third alert, reading screen with a counter, Hijri date |
| v0.10 | «في دعائي»: people the user prays for, with answering-time reminders |
| v1.1 | Morning and evening adhkar, each dhikr on its own with a counter |
| v1.2 | Morning and evening adhkar reminders, qibla compass |
| v1.3 | Save from other apps: a share extension for texts and images |
| Later | Text from audio and video files (on-device speech to text) |
| v1.0 | Welcome screen, polish, accessibility, App Store prep |

## Privacy

All data stays on the device. No accounts, no analytics, no backend, no cloud sync.

One network request: when the user shares an X post with FARD, its link is sent to X to get the post's text.

## License

All rights reserved. The Amiri font is under the SIL Open Font License 1.1.

The text of Ayat al-Kursi, Al-Ikhlas, Al-Falaq and An-Nas is the Uthmani text from the [Tanzil Project](https://tanzil.net), used unchanged.
