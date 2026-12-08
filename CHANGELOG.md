## 1.0.5+58 — Android file-share launch fix

- Route Android file-share and launcher intents to the same `MainActivity` across tasks.
- Prevent duplicate Bifrost activity instances from splitting the active share/transfer session.
- Add a regression test for the Android single-task share/launcher configuration.

## 1.0.4+57 — Share text with nearby devices

- Add a Settings composer to send up to 64 KiB of UTF-8 text to a nearby Bifrost device over the local network.
- Show received text in an editable dialog with a Copy action on Android and Windows.
- Use Bifrost's existing direct local HTTP transport; messages are not end-to-end encrypted.

## 1.0.3+56 — Owner-curated streamable music

- Lock the playlist URL to an app-owner build setting; users can no longer replace it in Settings.
- Stream audio from a separate public GitHub Pages repository without bundling tracks into Bifrost.
- Add Android foreground media playback and notification/lock-screen controls, with play/pause, stop, next, previous, and repeat in Settings.

## 1.0.2+55 — Streamable music

- Add hosted JSON playlists for streaming music without bundling audio files with Bifrost.
- Add Settings playback controls for play/pause, stop, next, previous, and repeating the playlist.
- Add bilingual settings labels and setup instructions for hosting tracks and a playlist.

## 1.0.1+54 — Bug fixes

- Correct the “Legacy Theme” spelling throughout the app and release documentation.
- Fix Windows History’s **Open File Location** action so it opens the folder containing the received file, including custom save locations and paths with spaces.
- Preserve original filenames when receiving files through Android’s Files share flow; use isolated cache folders to prevent same-name collisions.
- Add Windows path handling regression tests and update Arabic What's New translations.

## 1.0.0+53 — Bifrost 1.0

- Bring the new Day, Sunset, and Night artwork themes to Windows with dedicated landscape backgrounds; Device Time uses the matching desktop artwork.
- Add the persisted “Legacy Theme” switch on Windows to restore the classic painter styles and Custom Color option, matching Android behavior.
- Make Sunset menus dark with white text in new artwork mode, while preserving its classic styling in Legacy Theme.
- Default Android installed-app transfer to a 3-column grid, with Auto and 4-column choices still available.
- Add regression coverage for desktop backgrounds and the app-picker default; refresh the release notes and Arabic What's New translations.

## 0.15.2+52 — Searchable build history

- Add an in-app Changelog that covers all 45 earlier versions with at least one successful Android or Windows build.
- Show platform coverage and whether each build was published; clearly label platform-only, unpublished, and pre-release builds.
- Add search by version or feature, refresh “What’s New?”, and translate the Changelog UI/status labels into Arabic.

## 0.15.1+51 — Sunset contrast and Device Time default

- Use black panels and white text for Sunset only in the new Android artwork mode; keep classic Sunset unchanged in “Legacy Theme”.
- Default brand-new installs to Device Time while preserving saved theme choices for existing users.
- Make the Settings glass background slightly more transparent.
- Refresh “What’s New?” and add Arabic translations for the release highlights.

## 0.15.0+50 — Full-screen Android theme artwork

- Use the supplied Day, Sunset, and Night images as the Android app-wide backgrounds, including startup, rather than limiting them to the splash screen.
- Keep the existing painter-based themes behind “Legacy Theme”; disable Custom Color in the new artwork mode and restore it in legacy mode.
- Fall back to Day if a saved Custom Color theme is encountered with legacy mode off.
- Refresh “What’s New?” with the current theme changes and translate the Legacy Theme switch copy and highlights into Arabic.
- Carry the refreshed logo through the Windows runner/taskbar icon and Windows installer icon.

## 0.14.10+48 — New branding and Android splash themes

- Replace the Bifrost logo across app icons, the Nearby header, and the startup welcome screen.
- Add Day, Sunset, and Night splash artwork on Android, with a persisted “Legacy Theme” switch to restore the classic appearance.
- Add a darker translucent blur treatment behind Settings for improved readability across themes.

## 0.14.3+41 — App picker and Windows drop fixes

- Fix the app picker returning to an empty screen after preparing selected apps by closing its route exactly once.
- Add selectable grid layouts: current automatic sizing, 3 columns, or 4 columns.
- Detect OBB files automatically, prompt whether to include them, and categorize apps as All, APK, or APK & OBB without exposing APK split details.
- Replace Windows `WM_DROPFILES`-only handling with an OLE drop target for Explorer file and folder drags; newly dropped files can queue while another transfer is running.

## 0.14.2+40 — Windows updater and notification fixes

- Close tray-resident Bifrost processes before the Windows installer replaces app files, then restart Bifrost if it was already running.
- Route Windows file and folder drops through the runner so they reach the transfer queue without a plugin dependency.
- Make repeated Start menu/shortcut launches restore and foreground the tray-resident instance instead of creating a duplicate window; forward file-open arguments to that instance.
- Show the total file size alongside transfer speed and ETA.
- Serialize Android transfer progress and cancellation notifications so a late progress update cannot recreate a cancelled notice.
- Make progress and background-receiving notifications dismissible; direct users to Settings to turn off background receiving.

## 0.14.1+39 — Faster Android app sharing

- Send eligible single-APK apps directly without creating an XAPK archive.
- Add multi-app selection, searchable type filters, and grid/list views to the app picker.
- Add optional OBB inclusion and progress reporting while preparing selected apps.
- Remove generated XAPK exports after successful sending and clean stale exports on startup.
- Keep History actions accurate when an automatically cleaned app package is no longer stored.

## 0.13.6+37 — Large transfers, compact queue, and Windows tray
- Rate-limit transfer progress notifications while preserving final byte counts; add a >200 MiB transfer regression test.
- Expand dropped folders into readable files and safely ignore invalid paths.
- Replace the expanded queue list with a compact summary and a reorderable/removable queue dialog.
- Add Windows minimize-to-tray behavior with Send files, Check for updates, and Exit actions.
- Update the English background activity text to “Keep Bifrost receiving while in background”.

## 0.13.5+36 — Arabic brand wording

- Use “بايفروست” throughout Arabic UI text.
- Correct the background activity description to “يواصل بايفروست العمل فالخلفية”.
- Rebind nearby-device discovery after Wi-Fi/hotspot interface changes and allow failed server startup to retry.

## 0.13.4+35 — Arabic About credit

- Update the About author credit to “تم برمجته بواسطة EFOMA” in Arabic and “Programmed by EFOMA” in English.

## 0.13.3+34 — Faster update progress handling

- Rate-limit Android progress-notification updates so each download chunk does not trigger a native notification call.
- Keep the GitHub release download streaming and update the notification periodically while it progresses.

## 0.13.2+33 — Persistent update downloads

- Store downloaded update packages in app support storage and reuse a matching version instead of downloading again.
- Show an install-ready prompt when a background download completes and when returning to Bifrost.
- Open the installer from the completion notification or Check for updates.
- Remove cached installers after the corresponding version is installed.

## 0.13.1+32 — Corrected requested Arabic wording

- Set the splash tagline, About credit, and background activity text to the requested Arabic wording.
- Fixed text-color picker hue dragging by avoiding a parent rebuild during pointer updates.

## 0.13.0+31 — Arabic language support

- Added English and Arabic language selection on the first-run screen and in Settings.
- Added reviewed Arabic UI strings and right-to-left layout support.
- Synchronized the app/About/update version to 0.13.0+31.

## 0.12.7+30 — Version reporting and update fix

- Corrected the in-app version shown in About and supplied to update checks.
- Synchronized the package, update-check, About, and current-version documentation values.

## 0.12.7+29 — Nearby branding correction

- Restored the original radar icon in the bottom Nearby navigation tab.
- Kept the supplied new artwork in the Nearby screen’s upper-left corner and as the Android and Windows app icon.

## 0.12.6+28 — Updated app icon

- Replaced the Android and Windows application icons with the supplied artwork.
- Updated the Nearby tab icon to match the new app branding.


## 0.6.0 — Transfer UX and lifecycle polish

- Added live transfer cards to the History tab with percentage progress for sending and receiving files.
- Added an immediate transfer-start snackbar on the sender and receiver.
- Added a Trust this device option on incoming offers so future offers from that device can be accepted automatically.
- Added a clear-history action.
- Persisted device names into the Settings field after app restart.
- Made Windows receiver instances use a fixed port so opening the PC app a second time does not create another discoverable receiver.
- Switched the sender back to a typed streaming pipeline so progress reporting does not require the slower manual request loop.

## 0.6.0 — Stable devices and transfer controls

Bifrost now creates a random device identity once and stores it separately from the editable device name. Two devices with the same name remain different devices, and trusted-device permissions survive an app restart or reboot.

Transfers can be cancelled from the sender while they are running. The cancellation is sent to the receiving device, partial files are deleted, and the History entry is marked Cancelled. Windows also has a drop zone for queuing files before choosing a nearby device.

Settings now includes a Background receiving toggle, a persistent Android ready notification while that mode is enabled, and a Trusted devices list with individual removal. Sender names are transmitted with offers so trusted entries can be labeled and refreshed when a device renames itself.

## 0.6.1+7 — Notification cleanup and file actions

Progress notifications now use stable per-transfer IDs and are explicitly removed when a transfer completes, fails, or is cancelled. This prevents abandoned progress bars from accumulating.

History entries now retain their local file path. Tapping an entry offers Open, Delete from History, and Open location on Windows. Phones omit the location option.

## 0.7.0+8 — Onboarding and device management

New installations now receive a first-run setup screen for choosing a device name and granting or changing the save-folder location. The default is Download/Bifrost on Android and Downloads/Bifrost on Windows, with a safe fallback if the platform does not permit automatic folder creation.

Trusted devices now live on their own management page with last-seen information, immediate refresh, confirmation before removal, and remove-all support. Windows History now labels the action Open File Location and passes Explorer the exact selected file path.

## 0.7.0+9 — Setup migration, Explorer selection, and Android updates

Older installations that have a device name but no configured save folder now receive the setup screen. Windows Open File Location now invokes Explorer through its command shell with the exact quoted file path. Android release builds now support stable keystore signing through GitHub Actions secrets, allowing future APKs to update in place after one migration install.

## 0.8.0+10 — Transfer resilience and speed visibility

Temporary socket, HTTP, and timeout failures now retry up to three times with a short backoff. Deliberate cancellation and receiver rejection still stop immediately. Nearby and live History cards now show measured transfer speed and estimated time remaining. The Android workflow also uses a parser-safe environment-variable condition for stable signing secrets.

## 0.9.0+11 — Native sharing and transfer polish

- Added Android Share menu support for single and multiple files.
- Added Android shared-file queue handling with safe temporary copies.
- Added Windows Explorer Send with Bifrost installer integration.
- Added APK-aware Install APK History action with the correct Android MIME type.
- Added missing-file warnings and stale History cleanup.
- Added per-file queue states: Queued, Sending, Completed, Failed, and Cancelled.
- Added peer address persistence for failed sent transfers.
- Added Retry transfer from History for failed sent files.
- Added transfer details dialog with status, device, size, time, speed, and path.
- Added batch completion summaries while keeping failed files queued.
- Added speed and ETA to Android progress notifications.
- Improved Windows Open File Location invocation and user feedback.
- Standardized visible Android and Windows app naming as Bifrost.

## 0.10.0+12 — Bifrost sky themes and branding

Bifrost now has three illustrated visual themes: Day with blue sky, clouds, and sunlight; Sunset with amber-orange sky, clouds, and a setting sun; and Night with deep blue sky, stars, and moonlight. The selected theme is saved across launches and can be changed from Settings.

A short startup splash now appears each time Bifrost opens, matching the active theme and showing the requested bold Bifrost title, tagline, and faint glow.

The supplied Neon Crystal Bridge icon is registered as a Flutter asset and generated into Android launcher icons and the Windows executable icon.

## 0.10.1+13 — Custom splash typography

- Added the supplied Mistical Spring font to the application assets.
- Applied Mistical Spring to the themed Bifrost startup title.
- Kept the tagline in a bold readable system font for clarity.

## 0.10.2+14 — High-resolution launcher icon

- Replaced the blurry 32×32 ICO source with the provided 646×648 Lightshot artwork.
- Cropped it to a clean square source and regenerated Android adaptive icons and the Windows executable icon.

## 0.10.3+15 — About section

- Made the Settings About section pressable.
- Added the requested EFOMA and Manus AI credit line.
- Added the app version, local-network description, platform targets, and Flutter/Dart information.

## 0.11.0+16 — Stabilization kickoff

This build begins the real-device quality pass. Settings now exposes a general Help & Troubleshooting page covering sending, Android Share, save locations, trusted devices, connections, and retries. The Windows installer metadata now identifies the v0.11 build correctly. A beginner-friendly real-device test plan is included as V0.11_TEST_PLAN.md.

## 0.11.1+17 — Theme controls and visual polish

The Nearby header now uses the sharp launcher artwork instead of the placeholder mark. The splash glow is yellow. Theme settings now include Use Device Time, a separate Custom Color atmosphere with coordinated gradients and panels, and an independent Text Color picker with presets and any-color hex input. Device-time mode changes between Day, Sunset, and Night automatically.
