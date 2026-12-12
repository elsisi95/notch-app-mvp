# Signing and submission checklist

Every step that costs money, accepts terms, signs something or submits to Apple is Ahmed's to do. Steps marked **(you)** are yours; the rest Claude can prepare in the repo.

## 1. Accounts (once)
1. **(you)** Join the Apple Developer Program at developer.apple.com/programs ($99 per year). Choose individual (your name shows as seller) or organisation (needs a D-U-N-S number and takes longer).
2. **(you)** In App Store Connect > Business, accept the Paid Applications agreement and fill in tax and banking. A paid app can't go on sale until this is active.

## 2. Identity and signing (once)
3. **(you)** In Certificates, Identifiers & Profiles, register an App ID with an explicit bundle ID you own, for example `com.<yourname>.lintel`. No extra capabilities are needed (sandbox and Apple Events are entitlements, not App ID capabilities).
4. Claude: replace `com.example.lintel` in `project.yml` with that bundle ID and set `DEVELOPMENT_TEAM` to your Team ID.
5. **(you)** Easiest path: on your Mac, open the project in Xcode, Signing & Capabilities > Team = your team, "Automatically manage signing" on. Xcode creates the Apple Distribution certificate, the Mac Installer Distribution certificate and the Mac App Store profile.
   CI path (optional, later): create an App Store Connect API key and export the two certificates; add them as GitHub repository secrets yourself. Claude can then add an archive-and-upload job. Never paste keys or certificates into chat.

## 3. Assets
6. App icon: a 1024 x 1024 master in an asset catalog. Not made yet; needs a designer or your choice of concept (Claude can draft concepts, but not copy competitors' look).
7. Screenshots: 16:10 at 2880 x 1800 (or 1280 x 800 minimum), 3 to 5, from a real MacBook. Shot list in app-store-listing.md.
8. Publish the privacy policy and a support page at public URLs. **(you)** approve publishing.

## 4. App Store Connect record
9. **(you)** My Apps > + > New App: platform macOS, name "Lintel" (this reserves the name if free), primary language English, the bundle ID from step 3, any SKU (e.g. LINTEL001).
10. Fill in from app-store-listing.md: subtitle, promo text, description, keywords, support URL, privacy policy URL, category Utilities / Productivity, price $4.99, age rating 4+.
11. App Privacy: "Data Not Collected".
12. Export compliance: the app only uses HTTPS through Apple's frameworks; `ITSAppUsesNonExemptEncryption` is already set to NO in Info.plist, so no question appears per build.
13. Paste the App Review notes from app-store-listing.md.

## 5. Build and upload
14. **(you)** On your Mac: set Release, Product > Archive, then Organizer > Distribute App > App Store Connect > Upload. Xcode signs with your distribution certificate.
15. Check in App Store Connect that the build finished processing and shows no missing-entitlement warnings.
16. **(you)** TestFlight (macOS): add yourself and a few testers; run docs/testing/real-mac-checklist.md on the TestFlight build, not a debug build.

## 6. Submit
17. **(you)** Select the build, answer the final questions, Submit for Review. Claude will not do this.
18. If review rejects the Spotify temporary exception (the main known risk): Claude removes the Spotify entitlement and hides the Spotify setting, and you resubmit with Apple Music only. Expect 1 to 3 days per review round.
19. **(you)** Choose manual release, then release when you're ready to promote.

## 7. After release
20. Watch Xcode Organizer > Crashes and App Store reviews daily for the first two weeks.
