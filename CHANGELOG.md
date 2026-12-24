# Changelog

All notable changes to FARD, one section per version.

## v1.3 · Save from other apps
- FARD appears in the iPhone share sheet: share a text or an image from another app and save it as a dua or a sunnah
- The text can be checked and edited before saving; text in images is read on the device
- X shares only a link, so FARD gets the post's text from X's public oEmbed service (the only network request in the app, made only for an X post the user shares)
- When another app shares only a link, the screen says so and the text can be pasted
- Saved texts wait in a small on-device folder and join the library when FARD opens
- New `FARDShare` extension, and a `FARDShared` folder for the code both the app and the extension use

## v1.2 · Adhkar reminders and qibla
- A daily reminder for the morning adhkar and one for the evening, each with its own time (Reminders screen)
- Tapping the reminder opens that set directly
- Adhkar texts: Ayat al-Kursi with full vowel marks, no narrator under Quran texts, and one repeated morning dhikr removed (24 morning, 23 evening)
- Qibla: a compass that turns with the phone, opened from the top of Home; it gives a light tap when the phone faces the qibla
- The direction is calculated on the device from the phone's location, which is not sent anywhere

## v1.1 · Morning and evening adhkar
- Two cards on Home, morning (25) and evening (23); the one that fits the time of day is highlighted
- Each set has its own page: the full list, a check on the finished ones, and a button to start or continue
- Each dhikr opens on its own with its source and a counter; when it is complete, the next one opens by itself
- Al-Ikhlas, Al-Falaq and An-Nas are written in full, each on its own screen
- Progress is saved on the device and starts again each day at 4 AM
- The texts are in `FARD/Resources/Adhkar/adhkar.json`, separate from the user's own duas

## v0.10 · In my duas
- «في دعائي»: a list of people the user prays for, each with a name and an optional intention (e.g. healing)
- Each person can have answering times; at that time a notification says "Pray for <name>" (with the intention)
- Home shows the first three names, or a button to add the first name
- Tapping anywhere on Today's dua or sunnah card opens it

## v0.9 · Answering times
- In each dua's writing screen, the user picks the answering times for that dua: the last third of the night, between the adhan and the iqama (at each adhan), the last hour of Friday
- At that time, the dua itself is sent as a notification, exactly as saved (nothing random)
- The Reminders screen shows the answering times in use and when each comes next, and lists duas with answering times
- Prayer times are calculated on the device from the phone's location (asked the first time a time is picked); the method follows the phone's region (Kuwait, Umm al-Qura, or Muslim World League)
- Reminders are scheduled a few days ahead and topped up each time the app opens
- A separate switch on the Reminders screen: an alert when the last third of the night begins
- One reminder card in the writing screen: the answering times first, then "Custom time" (time and days)
- Reading screen: tap any dua or sunnah to read it big and clear with the soft glow, and a counter for repeating it (tap anywhere to count)
- The Hijri date (Umm al-Qura) above the Home greeting
- The heart bounces and gives a light tap; smaller widget text

## v0.8 · Widget
- Home Screen widget with random duas and sunnahs from the user's own library, refreshed every 2 hours
- Small: one text (switches between a dua and a sunnah); medium: a dua and a sunnah side by side; large: up to 3 duas and 2 sunnahs
- The app shares only the texts with the widget, through an App Group on the device; nothing leaves the phone

## v0.7 · Sunnahs
- Sunnahs tab: the user writes the sunnahs they want to revive with the same writing screen (type, paste or from an image), with no source field
- A sunnah can have a reminder like a dua; the Reminders screen shows both, with a small "sunnah" label
- One of the user's sunnahs, picked at random once a day, at the top of the Sunnahs tab
- Library and Today's daily dua show duas only; existing duas are kept as duas
- New Home: a greeting that follows the time of day, today's dua and today's sunnah with where they are from and when they were added, the next reminder, the user's collections (tap one to open it in the library), and a big "Add a dua" button
- A heart on every dua card adds it to the favorites; favorites are pinned to the top of the library (sunnahs have no favorites)

## v0.6 · Collections
- The user can group duas in collections they name ("duas for my family", "provision"…); one dua can be in several
- Suggested names create a collection in one tap; "New collection" takes any name
- Library: filter by collection; long-press a collection to rename or delete it (its duas stay)
- Times and days now use Arabic-Indic digits (٣:٠٠), as in the design

## v0.5 · Today and splash
- After reading text from an image, the review screen's button is now **Continue**: it goes back to the writing screen with the text, so a reminder can be added before saving
- Today: one of the user's saved duas, picked at random once a day, and the next reminder
- Splash screen with the verse the app name comes from (Maryam 95), with a gentle fade (off when Reduce Motion is on)

## v0.4 · Reminders
- A reminder for each dua, like an alarm: time, repeat days (or every day), on/off switch
- The notification shows the dua text exactly as saved
- Notification permission is asked only when the first reminder is turned on
- Reminders screen: every reminder with its time, dua and days
- Deleting a dua also cancels its reminder
- Unit tests for triggers, days text and saving

## v0.3 · Image to text
- One writing screen: tap + and type or paste, like composing a post
- Photo button: pick an image, the Arabic text is read on the device with Apple Vision (no internet, no packages, no photo-library permission)
- Review screen: the original image, the recognized text with uncertain lines underlined, fix before saving
- Lines without Arabic letters (clock, noise) are skipped

## v0.2 · Dua library
- `Dua` SwiftData model, stored only on the device
- Add, edit and delete duas (delete asks first)
- Library: search that ignores harakat and hamza forms, All / Favorites filter
- Swipe actions, long-press menu, VoiceOver actions
- Unit tests: the app never changes a saved dua's text

## v0.1 · Setup
- Folders: Models, Views, ViewModels, Services, Resources
- Design tokens in one place (`AppColors`, `AppFonts`), bundled Amiri font
- Arabic only, right-to-left, String Catalog for every UI string
- Custom tab bar from the Figma design: Today, Library, Sunnahs, Reminders
- iOS 17+, iPhone only, `.gitignore` and README
