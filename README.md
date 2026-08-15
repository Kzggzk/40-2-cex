# Kairo / 时机

A calendar that refuses the grid.

Kairo draws a year as a **sky of stars**, a week as a **tide**, and a day as an **orbit**. Twenty-four solar terms sit in the sky as guide stars. Intentions are planted as **seeds** that bloom on a future date.

时机不是格子日历。一年是星空，一周是潮汐，一天是绕着「此刻」转的轨道。二十四节气是导航星。你还可以把一句意图种在未来的某一天。

Open `Kairo/Kairo.xcodeproj` on a Mac. That is the App Store binary.

## What is new about it

| View | Instead of | You see |
| --- | --- | --- |
| Sky 星空 | Month grid | 365 days as a golden-angle galaxy. Busy days shine. Solar terms are labeled. Pinch to drift. |
| Tide 潮汐 | Agenda list | A week as weather. High tide = dense days. Pearls on the wave are events. |
| Orbit 轨道 | Hour timeline | 24 hours around a sun that is *now*. Events are planets. Drag one to move it. |
| Seeds 种子 | Reminders | A sentence planted on a future day. It grows, then blooms with a local notification. |

There is no account and no developer server for events. Apple Calendar is optional: grant EventKit and the sky fills with real events; decline and Kairo still saves events on-device.

## Requirements to upload

You still need a Mac and an [Apple Developer Program](https://developer.apple.com/programs/) membership. Linux cannot sign or upload an iOS app. The project is otherwise complete:

- Native SwiftUI, iPhone + iPad, iOS 17+
- Bundle ID `app.kairo.timing` (change it if the name is taken)
- 1024×1024 App Store icon, no alpha
- Privacy manifest, calendar usage strings (en + 简体中文)
- `ITSAppUsesNonExemptEncryption = false`
- Unit tests for time math, solar terms, and seed growth
- Store listing copy in `AppStore/`
- Hosted legal pages: [`privacy.html`](privacy.html), [`support.html`](support.html)

## Upload in one sitting

1. On a Mac, install Xcode 16 or newer.
2. Open `Kairo/Kairo.xcodeproj`.
3. Signing & Capabilities → Team → your Apple ID team. Leave Automatic signing on.
4. If Xcode says the bundle ID is unavailable, change `PRODUCT_BUNDLE_IDENTIFIER` to something you own, for example `com.yourname.kairo`.
5. Run on a simulator. Walk through onboarding, grant calendar access (or skip and use on-device events), capture screenshots:
   - Sky with a selected star
   - Tide of a busy week
   - Orbit of today
   - Seeds
   Required sizes: iPhone 6.9" (or 6.7") and iPad 13" if you keep iPad on.
6. Product → Archive → Distribute App → App Store Connect → Upload.
7. In [App Store Connect](https://appstoreconnect.apple.com) create the app:
   - Name: **时机** (CN) / **Kairo** (US)
   - Primary language: Chinese (Simplified) or English
   - Bundle ID: the one you signed
   - SKU: `kairo-timing-001`
8. Paste the listing from `AppStore/METADATA.md`.
9. Privacy policy URL and support URL must be public. Enable GitHub Pages on this repo (Settings → Pages → Deploy from `main`, `/` root) so these resolve:
   - `https://kzggzk.github.io/40-2-cex/privacy.html`
   - `https://kzggzk.github.io/40-2-cex/support.html`
   If you use another host, put the same HTML there and update the two buttons in `SettingsView.swift`.
10. App Privacy: **Data Not Collected**.
11. Age rating: 4+. Category: Productivity. Export compliance: no custom encryption (already in Info.plist).
12. Submit for review. Notes are in `AppStore/REVIEW_NOTES.md`.

## Project layout

```
Kairo/Kairo.xcodeproj
Kairo/Kairo/          SwiftUI app
Kairo/KairoTests/     XCTest
AppStore/             listing + review notes
privacy.html          App Store privacy URL
support.html          App Store support URL
```

## License of the words

Solar-term verses in the app are original. Do not replace them with copyrighted poetry.
