# Changelog

## [4.8.2] - Unreleased
 - Added a "Home widget" entry to the settings to put a token on the home screen, the token list lets you link a token, or remove it from its widget
 - A token can now be on the home screen only once
 - The home widget asks for confirmation before a locked token is linked, because its code is only shown in the app
 - Fixed the code shown in the home widget being blurry
 - Fixed the home widget keeping the old name of a renamed token
 - Fixed the missing action icon of Steam tokens in the home widget
 - Fixed a home widget showing an error after its token was deleted, it now asks to link a token again
 - Fixed data of removed home widgets staying on the device
 - Fixed the code of a locked token being masked again without a way to show it, when the token was unlocked while its code was visible (#564)
 - The app icon on Android now has a blue background instead of a white one
 - Fixed pages opened from a link, like the token import, not reacting to taps while an introduction hint was shown
 - Fixed Google Authenticator exports failing to import entries whose name contains "?" or "#"
 - Fixed the same error message being shown over and over when an error repeats in quick succession, as with the QR scanner on iOS when the app was briefly put in the background
 - Fixed the app offering to send an error report on iOS when the connection to the server failed briefly, for example right after the app was opened again
 - VoiceOver and TalkBack now name the scan button and the counter button of HOTP tokens, read a token as one entry, and offer to show its actions, which otherwise only appear by swiping
 - VoiceOver and TalkBack now announce settings that cannot be used as disabled, no longer announce the arrow of each setting as an unnamed button, and name the fields and pages when adding a token manually
 - VoiceOver and TalkBack now name the close button of dialogs, the paste button, the help button of the token export, the buttons of containers and the button that opens the device settings
 - VoiceOver and TalkBack no longer announce the title of a dialog as its close button, and no longer read "Container Serial" before the name of a push token
 - VoiceOver and TalkBack no longer announce a button as dimmed during the short pause after tapping it
 - Fixed VoiceOver on iOS not being able to read the app while screenshots are disallowed (#570)
 - An error message is now shown when the screenshot setting could not be changed (#570)

## [4.8.1] - 2026.11.03
 - Push requests without a question from the server now show the issuer and account of the token
 - Fixed HOTP counter increments getting lost when codes are generated in quick succession
 - Fixed Steam tokens not using the current time step for their codes
 - Fixed the color of the TOTP countdown not updating when the theme is changed
 - Server errors during container operations are now shown as error messages instead of causing a crash

## [4.8.0] - 2026.08.12
 - Added a visibility toggle to password fields (#485)
 - Added a hint to exclude the app from battery optimization to keep the home screen widget up to date (#367)
 - Added a reason to declined push requests, which is sent to the server (#516)
 - Fixed flickering of the home screen widget on Android
 - Fixed the setting to close push requests automatically not being saved
 - Fixed enrolling tokens via container synchronization when a 'pia' enrollment URL is used
 - Improved error messages for unsupported passkey QR codes and invalid URLs
 - Updated the Android build to target SDK 36 and updated several dependencies

## [4.7.3] - 2026.05.28
 - Added an app-wide authentication method setting (PIN, biometrics, or either) (#491)
 - Added categories to the feedback form for more targeted feedback
 - Containers can now be deleted even if they are no longer registered or found on the server (#500)
 - Fixed an error when re-enrolling a container that was already finalized (#499)
 - Improved and localized error messages for server-side issues
 - Improved network error logging with more detailed information and correct log levels

## [4.7.2] - 2026.04.24
 - Updated the QR code scanning library

## [4.7.1] - 2026.04.20
 - Fixed an error that occurred when leaving the camera view too fast

## [4.7.0] - 2026.04.16
 - Added support for the new feature 'Push code to phone'
 - Added support for the 'app_force_unlock' policies
 - Error log is now scrolled from bottom to top to see the newest logs first
 - Unified all buttons with a standardized, consistent layout
 - Updated several dependencies

## [4.6.1] - 2025.12.08
 - Fixed an error with the expansion panel of the TokenFolder
 - Updated several dependencies

## [4.6.0] - 2025.11.13
 - A few minor bugs have been resolved to improve app stability
 - Internal components have been updated to maintain security and ensure compatibility with the latest devices

## [4.5.3] - 2025.06.05
 - An issue has been fixed where the label of the push token was hidden when the token was locked (#458)
 - The navigation bar is no longer superimposed over the app content on some devices

## [4.5.2] - 2025.04.25
 - Removed Push Token from the type selection of the "Add Token manually" scrren (#453)

## [4.5.1] - 2025.04.07
 - Added setting to show/hide background image
 - Added setting to allow taking screenshots (#449)
 - TOTP token now changes color in the last 5 seconds to indicate end of period (#429)
 - Fixed some minor issues

## [4.5.0] - 2025.02.18
 - Now supports the privacyIDEA container system (#413)
 - Fixed some minor issues

## [4.4.0] - 2024.11.22
 - It is now possible to export tokens where it can be ensured that they are not privacyIDEA tokens. (#331)
   Currently, it cannot be ruled out that tokens added via the QR code scanner originate from privacyIDEA.
   The differentiation will be improved in future versions.
 - Added support for privacyIDEA's "require presence".
 - Further import sources have been added.
 - Improved recognition of QR codes from image files.

## [4.3.0] - 2024-04-18
 - Support for importing tokens from Google, Aegis and 2FAS Authenticator has been added. More import sources will be added in the future.
 - Added feedback option to the settings.
 - Push tokens can now be moved to a separate list to not clutter the main list, because there is no interaction with them like with other token types.
 - Introductions have been added to help new users get started.
 - You can now search for tokens by tapping the magnifying glass in the upper right corner. (#83)
 - Added HomeWidget token for Android 12 and later. (#21)

## [4.2.3] - 2023-12-11
 - Fixed some minor issues
 - Improved app stability
 - Added link to privacy policy

## [4.2.2] - 2023-11-08
 - Fixed an issue that occurred when reordering a push token during rollout.
 - Fixed denying permissions throwing an error
 - Fixed camera issue with Android SDK 23 or lower
 - Fixed an error when launching a website
 - Implemented more unit tests
 - Implemented integration tests
 - Removed shadow in iOS due to flickering (workaroud)
 - Replaced misunderstood button in intro screen
 - Added a new status bar that appears when something has gone wrong that is not an application error.

## [4.2.1] - Version skipped

## [4.2.0] - 2023-09-27
 - Support for daypasswordtokens
 - Added folders to group tokens
 - Added an errorlog menu to settings
 - Token can be sorted per drag and drop now to work with folders
 - Replaced the button to view the onboarding with a button to create a new folder
 - Replaced the splashscreen with a new one
 - Removed migration option from settings
 - Fixed a problem when the Image of a token could not be loaded (no internet connection or wrong url)

## [4.1.1] - 2023-05-12

- Communicate declined push requests to the server
- Fixed notification permissions for Android 13
- Fixed causes for crashes related to networking

## [4.1.0] - 2022-11-25

### Added
- Push token can be locked
- Polish translation
- 'appimage' field in QR codes will be read and the image will be shown on the left side of the row

### Fixed
- Fixed several causes for app crashes
- Fixed scanning of QR codes which do not adhere strictly to the standard
- Fixed cancellation of scanning process on iOS (#255)
- Fixed a problem where each time the onboarding screen was closed, a new main screen was stacked on top the already existing one (#267)


## [4.0.0] - 2022-06-13

### Added

- Registered app to handle 'otpauth' links on Android and iOS
- Totp percent indicator
- Improved look and feel
- Onboarding experience
- Reorder token
- Lock tokens by default functionality
- Improved error handling
- Automatically enable poll on push token
- Poll on app resume


### Changed

- Updated plugins
- Replaced deprecated plugins for app theme and QR-code scanning
- Refactored for better life-cycle handling
- Use new framework for localizations and translations
- Migrated app to null-safety
- Added debug-'flavor' to allow parallel install of release and debug version on Android
- Add default firebase configuration for app
- Added option to secure tokens by requiring device credentials or biometrics to access otps and to accept push challenges
- Improvements to the User Interface

### Removed

- Removed support for custom firebase projects


## [3.1.5] - 2021-10-21

### Changed

- Changed error message on failing POST request (due to null values in body) to be more informative
- Generalized custom method for GET requests and added error handling for parameters that are null
- Automatic polling does not get deactivated if no push token exists (#218)
- Made error reports more helpful by also reporting the error type besides it's own description

## [3.1.4] - 2021-07-22

### Added

- Added description for why the app need network access on iOS

### Changed

- Changed android api target level to 30 (#175)
- Subject of error reports now start with version number (#179)
- Enable automatic polling per default on all devices (to fix missing push challenges on iOS) (#180)
- Reduced automatic polling interval to three (3) seconds (#180)

### Fixed

- Fixed failing network request when rolling out push tokens on iOS 14+
- Added fix for null check operator being used on null value in the animation controller for TOTP
  tokens

## [3.1.3] - 2021-06-24

### Added

- Added support for poll-only tokens introduced in privacyIDEA v3.7.+ (#158)
- Added french translation, thanks to *NicolasB CD48*

### Changed

- Removed error reporting on known exception when push tokens are used but no network connection is
  available
- The issuer of tokens is shown additionally to its label (#162)
- The issuer of tokens is parsed from the label part of the otpauth URI also (#162)

### Fixed

- Fixed calling animation controller when it doesn't exist
- Fixed error when receiving challenges for non-existing tokens
- Fixed PaddingError on loading tokens on some devices

## [3.1.2] - 2021-04-22

### Fixed

- Fixed broken ui updates for TOTP tokens
- Fixed parsing issues for QR codes
- Fixed error when scanning qr codes is interrupted
- Added fix for secure storage issue, including dialog to inform affected users how to fix the error

## [3.1.1] - 2021-03-31

### Fixed

- Fixed attempt ui update on non-existing elements (#122)
- Fixed parsing of token issuer and label (#126)

## [3.1.0] - 2021-02-09

### Added

- Added error reporting to the application. Uncaught errors can be voluntarily send to support via (#114)
  e-mail.

## [3.0.12] - 2021-02-09

### Added

- Added missing German translations for synchronizing push tokens

### Changed

- Notification with sound is shown when the app is open now too (#104)
- Synchronized progress indicator of totp tokens (#39)
- Migrating tokens from app versions prior to 3.0.0 is now a manual process accessible in the (#115)
  settings
- Synchronization of push tokens can be canceled (#111)

### Fixed

- Fixed errors occurring by automatic migration of tokens from prior versions by removing automatic
  migration
- Handle failing synchronization of push tokens by informing the user and closing the dialog (#111)
- To prevent bugs, push settings are only accessible if at least one push token is fully enrolled (#117)
- Uri encoded characters (e.g. @ as %40) are now correctly displayed for token labels (#108)

## [3.0.8] - 2021-01-07

### Added

- Automatic synchronization of push tokens (#84)
- Manual synchronization of push tokens through apps settings (#84)
- Added user agent property to network requests
- User guide on app start, that explains some functionality (#75)

### Changed

- Changed logos in app from png to svg to better support different screen sizes (#97)

### Fixed

- Fixed calculation of otp for TOTP tokens with shorter seed length

## [3.0.7] - 2020-11-12

### Fixed

- Fixed showing push notifications that were received when the app is closed
- Fixed deleting expired push request when the app is opened

## [3.0.6] - 2020-11-11

### Added

- Automatic migration of tokens from version prior to 3.0.0
- Push challenges can now be activly polled from the server
- Added option to automatically poll push challenges from server (only when the app is open)

## [3.0.4] - 2020-09-30

### Changed

- Changed internal serialization of the tokens

## 3.0.0 - 2020-09-15

### Added

- Tokens can be renamed or deleted by swiping to the left side of the screen
- Added theme setting to the app, the user can choose between a light and a dark theme

### Changed

- Using new engine to program the app
- parallel development of android and ios version

[4.0.0]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.5...v4.0.0

[3.1.5]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.4...v3.1.5

[3.1.4]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.3...v3.1.4

[3.1.3]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.2...v3.1.3

[3.1.2]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.1...v3.1.2

[3.1.1]: https://github.com/privacyidea/pi-authenticator/compare/v3.1.0...v3.1.1

[3.1.0]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.12...v3.1.0

[3.0.12]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.8...v3.0.12

[3.0.8]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.7...v3.0.8

[3.0.7]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.6...v3.0.7

[3.0.6]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.4...v3.0.6

[3.0.4]: https://github.com/privacyidea/pi-authenticator/compare/v3.0.0...v3.0.4
