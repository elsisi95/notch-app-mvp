# Promotion plan (draft)

Nothing here is posted until Ahmed approves each post. Budget is $0 unless he decides otherwise.

## Positioning
"The notch app that stays out of your way." Every post leads with full-screen hiding and accidental-open complaints, because those are the most-reported problems with existing notch apps (see docs/research/complaints.md). Avoid naming competitors in ads or the listing; comparisons are fine in Reddit replies where people ask.

## Before launch (2 weeks)
1. Real-Mac test pass (see docs/testing/real-mac-checklist.md) and a 15-second screen recording: open on hover, play/pause, drag a file out, go full screen and the panel disappears.
2. Landing page live with an email "notify me" box (needs a form service; ask first).
3. TestFlight for Mac with 20 to 50 testers from r/macapps and friends. Ask specifically about full screen and external monitors.
4. Prepare 5 promo codes for reviewers (App Store Connect gives 100 per version).

## Launch week
- **r/macapps:** a "made this" post with the recording, the price and an honest list of what it doesn't do (other players, HUD). Reply to every comment for 48 hours.
- **Product Hunt:** launch Tuesday to Thursday, 00:01 Pacific. Tagline: "The notch app that stays out of your way."
- **Hacker News:** "Show HN" focused on the engineering: no polling, no private APIs, how full-screen detection works.
- **X / Mastodon / Bluesky:** the recording, plus a thread on why the app uses no CPU while idle.
- **Mac sites:** short pitch emails with a promo code to sites that cover menu bar utilities (MacStories, 9to5Mac tips, MacMenuBar.com listing, Setapp-style roundups).

## After launch
- Answer every App Store review in the first month.
- Watch for full-screen or multi-display bug reports first; they are the promise.
- Track: units per day, conversion from the product page (App Analytics), refund requests, crash reports (Xcode Organizer).
- A launch-week discount to $2.99 only if week one sells under ~30 copies.

## Ideas that fit the brief (not features to build now)
- Short "what's different" comparison video for YouTube Shorts / TikTok.
- A free "Lite" version is not recommended: it splits reviews and the paid price is already low.
