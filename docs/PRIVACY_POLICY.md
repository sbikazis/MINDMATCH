# MINDMATCH Privacy Notice

**Last updated: 20 December 2026**

MINDMATCH is an offline-first social quiz game. No account is required. Solo play, local profile details, and quiz history are stored on your device. Optional live rooms are different: when you choose to create or join a room and accept the in-app sharing prompt, the answers and display name for that round are sent to the MINDMATCH room service for live scoring and synchronization.

## Information stored on your device

- Solo quiz answers are processed on your device to calculate results.
- The app can save up to 50 recent quiz results, including selected answers, question identifiers, completion dates, and (for friend challenges) the friend's answer choices. This history stays in the app's private storage.
- Optional profile details (display name, bio, region) and the profile photo you select are stored in the app's private storage.
- Mind Passport progress, XP, discovered themes, and journey achievements are stored locally on this device.
- Mind Mystery results are stored in quiz history as recreational puzzle scores and selected answers. They are not intelligence or psychological assessments.
- Weekly Wrapped is calculated from saved quiz sessions on this device in the most recent seven-day window. It does not estimate missing activity.
- You can review saved reports from the Profile screen. The Privacy & Data screen lets you separately clear saved reports, reset Mind Passport progress, or delete profile details and the saved avatar. These actions are separate and require confirmation.
- Optional daily reminders are scheduled locally on the device. Reminder times and notification settings are not sent to a MINDMATCH server.
- Clearing app data or uninstalling the app removes local app data, subject to your device's backup settings.

## Challenge codes and sharing

An MM1 challenge code contains the creator's selected answer indexes and question identifiers so a friend can answer the same questions. It is encoded for portability, not encrypted. Anyone who receives the code may be able to read the encoded choices. Share it only with people you trust and never use it to send sensitive information.

When you choose to share a challenge or result, the app passes it to your operating system's share interface. The messaging or social service you choose handles that content under its own privacy policy. Copies already sent may remain in recipients' messages even if you delete local history or uninstall MINDMATCH.

## Live rooms

Live rooms use a separate 10-character room code as a locator; the code itself does not contain answers. If you choose to create or join a room, and accept the in-app consent prompt, the selected question identifiers, answers, and display name you enter for that round are sent over an encrypted connection to the Cloudflare-hosted MINDMATCH room service for scoring and synchronization. Do not join if you do not agree to this processing.

The room service temporarily stores the host's answers, participant submissions, and participant display names. Room data is scheduled for deletion when the host closes the room (after a 60-second cleanup delay) or when the room reaches its 24-hour expiry. Cloudflare's scheduled cleanup may take additional processing time. The service stores hashed access credentials rather than raw room tokens. Live-room answers are not added to your on-device history, a MINDMATCH cloud account, or an advertising profile.

Cloudflare, as the hosting provider, may process network metadata. The MINDMATCH rate limiter hashes client IP addresses before using them and does not persist raw IP addresses in room storage.

## Advertising and third-party data

MINDMATCH uses the Google Mobile Ads SDK to display banner, native, and occasional interstitial advertisements. Rewarded ads are reserved for optional features that explicitly offer a reward. MINDMATCH does not send quiz answers or live-room codes to Google for ad targeting.

When ad requests are made, Google and its advertising partners may process information such as the device IP address (which can be used to estimate general location), advertising or other device identifiers, ad views and taps or other app interactions, and diagnostic or performance information. These data may be used for ad delivery, measurement, analytics, and fraud prevention. The exact data processed can depend on device settings, consent choices, and enabled ad features. Google states that Mobile Ads SDK data is encrypted in transit. See [Google's Mobile Ads privacy and data disclosure information](https://developers.google.com/admob/android/privacy).

Where required, the Google User Messaging Platform (UMP) presents consent and privacy choices before ads are requested. You can revisit your choices through the in-app ad privacy options when available. Ads may be personalized or non-personalized depending on applicable rules and your choices. For more information, see [How Google uses information from sites or apps that use its services](https://policies.google.com/technologies/partner-sites).

## Permissions

The app uses the operating system's share interface when you choose to share a challenge or result, and the system photo picker when you choose a profile photo. Only the photo you select is copied into the app's private storage. The app does not need broad photo-library access, contacts, precise location, microphone, or camera for its current features.

## Children

MINDMATCH is not designed to collect personal information from children. Do not include sensitive personal information in quiz answers or challenge codes. The publisher must keep the app's store age/content rating and data disclosures accurate for the released version.

## Security

Live-room connections use HTTPS/WSS. Room access credentials are random tokens whose hashes are stored by the server. Answer data is retained only for the short-lived room period described above. No method of storage or transmission is completely secure. Challenge codes are readable data, not encrypted messages.

## Changes

This notice should be updated whenever app features, SDK versions, enabled ad features, or data practices change. The publisher must keep this notice and the Google Play Data safety form aligned with the exact release configuration.

## Contact and support

For questions about this notice or the app, use the [MINDMATCH support page](https://sbikazis.github.io/MINDMATCH/support.html). Do not post private information, passwords, or challenge codes in public support requests.
