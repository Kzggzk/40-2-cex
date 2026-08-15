# App Review Notes

Kairo is a calendar. There is no account and no password.

How to use it in review:

1. Launch the app. Tap through the four onboarding cards, then “Enter the sky”.
2. The system calendar prompt appears. Granting Full Access shows real device events as stars and planets. Declining still works: events you create are stored on-device, and a labeled “Constellation preview” can fill an empty sky. Preview events are not written to EventKit. Turn them off in Settings → “Show a preview constellation when empty”.
3. Sky: pinch and tap a star. Tide: swipe weeks with the chevrons; tap a day. Orbit: tap a planet to edit; use “Place an event” to add. Seeds: type a sentence, pick a date, plant.
4. Settings explains calendar access and contains the privacy text.

Permissions:

- Calendar (optional): read/write via EventKit so the visualizations have real data.
- Notifications (optional): local bloom reminder for a seed. No push certificate.

Encryption: ITSAppUsesNonExemptEncryption is false. Standard HTTPS is not used for user data; the app is local-first.

URLs that must stay online during review:

- Privacy: https://kzggzk.github.io/40-2-cex/privacy.html
- Support: https://kzggzk.github.io/40-2-cex/support.html
