# macOS notch / "Dynamic Island" apps: competitor matrix

Compiled 12 December 2026. Every claim is followed by its source. Where sources disagree, both figures are given. "Unverified" means no primary or reliable source was found.

**About the sources.** Several of the "best notch apps" round-ups used here are written by a competing vendor: Notchable, FavTray, Notchy, Droppy, MacNotch, and the MacUpdate/MacObserver pieces, which carry NotchNook discount codes. I used them only to cross-check prices and to find apps, and say so wherever a figure comes from one. The official Alcove site (tryalcove.com) blocks automated reading, so most Alcove facts are secondary. GitHub API access was not available in this session, so star counts come from the repo pages as cached on the dates shown.

## 1. Summary table

MAS = Mac App Store. "Direct" = sold or downloaded from the developer's site, GitHub or Homebrew.

| App | Price and model | MAS? | Media | File shelf | HUD replace | Non-notch Macs | Multi-display | Notes |
|---|---|---|---|---|---|---|---|---|
| **NotchNook** (lo.cafe) | Pro $19 lifetime or $3/mo; Classic $15 lifetime or $2/mo; 2 Macs; 48 h trial ([lo.cafe](https://lo.cafe/journal/what-happened-to-notchnook/)) | **No**, direct only ([lo.cafe](https://lo.cafe/journal/what-happened-to-notchnook/)) | Yes, plus lyrics (players not named) | Yes ("Pockets") | Unverified | Yes (Pro) | Yes (Pro, external monitors) | Market leader. Also ships on Windows. Pro needs Apple silicon. |
| **Alcove** (Henrik Ruscon) | One-time; $12.99 (Nov 2026 checks), other sources say $14.99 or $17; 3 devices; 48–72 h trial | **No** listing found; DMG plus Homebrew | Yes | **No** (announced, not released) | Yes | Unverified | Unverified | Most polished visually; macOS 15+ per round-ups (download page says 14) |
| **boring.notch** (TheBoredTeam) | Free, **GPL-3.0** (`LICENSE`) | **No**, GitHub/Homebrew, not notarized | Yes, via MediaRemote adapter | Yes, plus AirDrop | Yes (volume, brightness, backlight) | Yes (per round-ups) | Partial | 11.5k stars. Biggest open-source option. |
| **ILoveNotch** (Niyam Vora) | Free (MIT) direct; **$1.99 on MAS** | **Yes** ([id6815805975](https://apps.apple.com/app/id6815805975)); MAS build drops AI usage, agents, Sound tab, Android sharing | Music and Spotify (MAS) | Yes, plus AirDrop | No | Yes (pill / menu-bar notch) | Yes (one engine per display) | Small (about 11–64 stars). The closest proof that a sandboxed version works. |
| **NotchNest** (Satnam Singh) | Free, plus Premium $2.99/mo, $14.99 lifetime (HK$18/mo, HK$118/yr, HK$88 lifetime) | **Yes** ([id6747612321](https://apps.apple.com/hk/app/id6747612321)) | Spotify, Apple Music | Yes ("File-Tray") | No | Yes | Yes | Not enough ratings to show |
| **DynamicLake Pro** (Aviorrok) | One-time, $12.90–$16.90 across sources; 3 Macs | **No**, direct (site and Gumroad) | Yes | Partial (DynaClip/DynaDrop) | Volume and brightness | Yes (floats) | Yes | Needs Accessibility and Notification permissions. Has a plugin market. |
| **MediaMate** (Wouter Hennen) | €6.99 one-time on Gumroad, free demo; reportedly **not on sale now** | **No**, Gumroad/Homebrew | Yes (Music, Spotify, Chrome) | No | Yes (core feature) | Yes (per MacNotch) | External via Lunar/BetterDisplay | Reportedly crashes on macOS 27 and developer unresponsive (unverified) |
| **Atoll** (Ebullioscopic) | Free, **GPL-3.0** (`LICENSE`) | **No**, GitHub DMG/Homebrew | Music, Spotify, Cider | Yes | Battery HUDs | **No** in stable (beta adds an island) | Unverified | 5.2k stars. Built on boring.notch code. Also has a terminal and system stats. |
| **NotchDrop** (Lakr233) | Free (MIT) to build; **$1.99 on MAS** | **Yes** ([id6529528324](https://apps.apple.com/app/notchdrop/id6529528324)) | No | Yes (core), plus AirDrop | No | Unverified | Unverified | 2.1k stars. Shelf only. boring.notch reuses its code (MIT). |
| **NotchBox** (TinFine) | Free, Pro IAP $7.99 (US listing seen; others say $4.99) | **Yes** ([id6737410946](https://apps.apple.com/au/app/id6737410946)) | Apple Music, Spotify, Safari web players | Yes, plus AirDrop | No | Unverified | Unverified | Sandboxed feature-rich example. A review says Roon and Qobuz don't work. |
| **NotchBuddy** | Free, Pro $1.99/mo or $9.99–$14.99 lifetime | **Yes** ([id6768144549](https://apps.apple.com/app/id6768144549)) | Music, Spotify, Safari/Chrome extensions | Yes | No | Yes | Yes | Developer tools, AI usage tracker |
| **NotchThings** | Free, $6.99 lifetime | **Yes** ([id6762610441](https://apps.apple.com/us/app/notchthings/id6762610441)) | Yes, plus volume mixer | Yes (AirDrop shelf) | No | Unverified | Yes (choose screen or follow cursor) | macOS 15.6+ |
| **Perch** | Free; $3.99/mo, $14.99/yr, $24.99–$49.99 lifetime | **Yes** ([id6742724228](https://apps.apple.com/app/perch/id6742724228)) | Yes | Yes | No | Yes | Unverified | |
| **NotchPulse** | Free; $0.29/mo, $2.49/yr, $5.99 lifetime | **Yes** ([id6762262716](https://apps.apple.com/app/id6762262716)) | Yes | No | No | Unverified | Unverified | Widget dashboard, browser |
| **Notchkin** (Daniel Stankowski) | $4.99 on MAS; also on Setapp | **Yes** ([id6773256913](https://apps.apple.com/app/id6773256913)) | No | No | No | Unverified | Opens on the active screen | Notes app only |
| **MacNotch** | $22.99 one-time or $3.99/mo (vendor page); Setapp; $4.99/mo standalone on Setapp page | **No** listing found (Setapp + direct) | Spotify, Music, YouTube, browsers | Drop actions (AirDrop, zip) | No | Yes (vendor claim) | External option | 92% from 51 Setapp ratings; recent complaints about lag and SSD writes |
| **Droppy** (Jordy Spruit) | $9.99 one-time, 2 Macs, 3-day trial | **No** listing found; direct, notarized | Yes, plus lyrics | Yes | Unverified | Yes | Yes (per display) | 55+ add-ons, coding-agent monitor |
| **Notchy** (Vishva Variya) | $24.99 one-time, 7-day trial (vendor); Product Hunt says "free" | **No** listing found; direct | Yes, plus lyrics | Yes | Yes | Yes | Unverified | Conflicting price |
| **TopNotch** | Free | No | Widget only | No | No | n/a | n/a | Notch hider, not a competitor (see section 2.13) |
| **"NotchBook"** | — | — | — | — | — | — | — | **Doesn't exist as a separate app.** It appears to be a typo for NotchNook. |

Other apps with some traction, not profiled in depth: Seam ($19.90), Crest ($14.99–$17.99), Halo ($9.99), Sapphire (free/AGPL with AI tiers), Brow, OneNotch, MewNotch (free, GPL-3.0, HUDs only), NotchSpace, Notch Plus, NotchStar, FavShelf, Vorssaint, NotchBrowser ($3.99 on MAS), NotchCam ($0.99 on MAS). Sources: [Notchable](https://notchable.com/blog/best-mac-notch-apps-2026), [FavTray](https://favtray.com/blog/dynamic-island-for-mac-notch-apps), [Notchy](https://notchy.dev/best-mac-notch-apps/), [NotchBrowser MAS](https://apps.apple.com/app/id6760988979).

## 2. App sections

### 2.1 NotchNook (lo.cafe)
- Rebuilt as **NotchNook Pro**. The original continues as **NotchNook Classic** (1.6.21). Pro 2.0.14 was released 2 Dec 2026. https://lo.cafe/journal/what-happened-to-notchnook/
- **Price:** Pro $19 one-time or $3/mo; Classic $15 one-time or $2/mo. Each license covers 2 Macs, with a 48-hour no-card trial and a 7-day refund on direct purchases. https://lo.cafe/journal/what-happened-to-notchnook/
  - The home page showed a December sale of $15 for Pro lifetime, a $21 Pro + Magic Dock bundle, and a "Pass" subscription from $3.33/mo. https://lo.cafe/
  - Older figures were $24 lifetime and $3/mo (April 2026). https://www.macupdate.com/comparisons/notchnook-vs-alcove-whats-the-best-macbook-notch-app-in-2026
- **Distribution:** "sold directly by lo.cafe, not on the Mac App Store." https://lo.cafe/journal/what-happened-to-notchnook/
  - It has left Setapp and Homebrew, per a competitor's blog. https://getdroppy.app/blog/best-mac-notch-apps-2026
  - setapp.com/apps/notchnook no longer lists it. https://setapp.com/apps/notchnook
- **Requirements:** Pro needs Apple silicon and macOS 14.6+. Classic runs on Intel or Apple silicon with macOS 14.6+. A Windows 10/11 version also exists. https://lo.cafe/journal/what-happened-to-notchnook/
- **Features:** music controls, lyrics, Calendar, "Pockets" file transfer, clipboard history, Prompter, coding-agent activity (Claude Code, Codex), notes, timer. https://lo.cafe/journal/installing-notchnook-from-lo-cafe/
  - Also AirDrop, plus Camera, Calendar and Notes widgets. https://www.macupdate.com/comparisons/notchnook-vs-alcove-whats-the-best-macbook-notch-app-in-2026
  - Supported players are not named. Unverified.
- **Non-notch and multi-display:** Pro works on a notchless screen (opened with a handle at the top) and on external monitors. https://lo.cafe/journal/installing-notchnook-from-lo-cafe/
- **Permissions:** Calendar and camera are requested when the feature is set up. Accessibility is not mentioned. https://lo.cafe/journal/installing-notchnook-from-lo-cafe/
- **Complaints:** battery drain on a MacBook Air. The developer acknowledged high CPU and battery drain after 1.5.2 and suggested rolling back to 1.4.6 (around Aug 2025). https://forums.macrumors.com/threads/notchnook.2463695/

### 2.2 Alcove (tryalcove.com, Henrik Ruscon, Sweden)
- **Developer:** Henrik Ruscon. Proprietary, Swift 6. https://alternativeto.net/software/alcove/about
- **Price:** one-time, but sources disagree:
  - $17. https://alternativeto.net/software/alcove/about
  - $14.99. https://bryans.blog/alcove-review-the-macbook-notch-finally-has-a-purpose/
  - $14.99 (July 2026). https://macnotch.io/compare/best-mac-notch-apps
  - $12.99 for 3 Macs (Nov 2026 checks). https://favtray.com/blog/dynamic-island-for-mac-notch-apps and https://notchable.com/blog/best-mac-notch-apps-2026
  - The official price page couldn't be read (robots blocked). Treat **$12.99 as most recent but unverified at source**.
- **License and trial:** up to 3 devices at once; 48-hour trial; "no current discounts and likely never will be." https://tryalcove.com/faqs
- **Distribution:** DMG download (v1.2.1, "Minimum macOS 14 Sonoma"). https://tryalcove.com/download
  - Homebrew: `brew install --cask alcove`. https://alternativeto.net/software/alcove/about
  - No Mac App Store listing found (my search turned up none). Treat as direct-only.
  - Round-ups say macOS 15+. https://notchy.dev/best-mac-notch-apps/
- **Features:** fluid transitions, notifications, live activities, swipe gestures, customizable HUDs, Lock Screen presence, now playing. https://alternativeto.net/software/alcove/about
  - No Tray, Mirror or Calendar. https://alternativeto.net/software/alcove/about
  - A file tray has been announced but not released. https://nextjs-tailwindcss-blog-template-main.vercel.app/blogs/best-notch-apps-macbook (low-credibility template blog)
- **Complaints:**
  - After macOS 15.4, rich media info (artwork, title, duration) only worked for Spotify and Apple Music.
  - The sole developer was absent for a period before updates resumed.
  - Source: https://alternativeto.net/software/alcove/about
  - "less compelling if you mostly use external displays." https://bryans.blog/alcove-review-the-macbook-notch-finally-has-a-purpose/
- **Non-notch and multi-display:** unverified.

### 2.3 boring.notch (TheBoredTeam)
- **License: GNU GPL v3.** The file is named **`LICENSE`**; its text begins "GNU GENERAL PUBLIC LICENSE / Version 3, 29 June 2007." https://github.com/TheBoredTeam/boring.notch/blob/main/LICENSE
  - The repo also has a `THIRD_PARTY_LICENSES` file covering MediaRemoteAdapter (BSD-3), Calendr (MIT), DynamicNotchKit (MIT), NotchDrop (MIT) and Parrot (MPL-2.0). https://github.com/TheBoredTeam/boring.notch/blob/main/THIRD_PARTY_LICENSES
  - **GPL-3.0 is copyleft. Do not copy code from it into a closed-source App Store app.**
- **Traction:** 11.5k stars, 1.3k forks (page cached 7 Dec 2026). https://github.com/TheBoredTeam/boring.notch
- **Price and distribution:** free.
  - DMG is **not notarized** ("We don't have an Apple Developer account (yet)"); Homebrew cask also offered. https://github.com/TheBoredTeam/boring.notch
  - Not on the App Store. https://macnotch.io/compare/best-mac-notch-apps
- **Requirements:** macOS 14+, Apple silicon or Intel. https://github.com/TheBoredTeam/boring.notch
- **Features:** playback live activity, calendar, reminders, file shelf with AirDrop, battery indicator, volume/brightness/backlight HUD replacement, mirror. https://github.com/TheBoredTeam/boring.notch
  - Version 2.8 (testing) adds notifications, a weekly calendar and audio-output switching. https://nextjs-tailwindcss-blog-template-main.vercel.app/blogs/best-notch-apps-macbook (low credibility)
- **Private API:** it bundles `mediaremote-adapter` to read Now Playing on macOS 15.4+. https://github.com/TheBoredTeam/boring.notch
  - That adapter works by running the private **MediaRemote** framework through `/usr/bin/perl`, which macOS lets use MediaRemote because its bundle ID starts with `com.apple.`. https://github.com/ungive/mediaremote-adapter
  - This is a private-API workaround and not App-Store-safe.
- **Non-notch:** works without a notch, per competitor blogs. https://getdroppy.app/blog/best-mac-notch-apps-2026 and https://macnotch.io/compare/best-mac-notch-apps
- **Multi-display:** the roadmap lists "finetuning on different display sizes." https://github.com/TheBoredTeam/boring.notch

### 2.4 ILoveNotch (Niyam Vora): it exists
- A real, small open-source app. "Free, open-source notch app for MacBooks…" Licensed MIT (`LICENSE`), with `THIRD_PARTY_NOTICES.md`. https://github.com/niyamvora/ILoveNotch
  - github.com/amanko23/ILoveNotch is a 0-star fork. https://github.com/amanko23/ILoveNotch
- **Traction:** 11 stars (cached Oct 2026). https://github.com/niyamvora/ILoveNotch
  - An HN Show post for 2.0 (21 Nov 2026) got 5 points and listed 47–64 stars. https://hnshowcase.com/post/50588088/ilovenotch-2-0-an-open-source-mac-notch-app-with-a-telepromp
- **Price and distribution:** free as a DMG or via Homebrew; **$1.99 on the Mac App Store**. https://niyamvora.github.io/ILoveNotch/ and https://apps.apple.com/app/id6815805975
  - MAS listing: Niyam Vora, macOS 14.6+, "Developer does not collect any data," no rating yet. https://apps.apple.com/app/id6815805975
- **Sandbox split:** "AI Usage and Agents features are only in the direct download, because the App Store's sandbox doesn't allow them." https://niyamvora.github.io/ILoveNotch/
  - The README says the MAS edition also omits the Sound tab and Android sharing. https://github.com/niyamvora/ILoveNotch
- **Media:** the MAS listing says it shows Music and Spotify with controls and the Music queue. https://apps.apple.com/app/id6815805975
  - The direct build uses mediaremote-adapter through perl, falling back to "Music and Spotify's public notifications." https://github.com/niyamvora/ILoveNotch
- **Non-notch and multi-display:** on displays without a notch it draws a menu-bar notch or a pill, and runs one engine per display. https://github.com/niyamvora/ILoveNotch
- **Takeaway:** ILoveNotch is a useful real-world example of the feature set a sandboxed App Store notch app can ship (Music and Spotify, shelf, calendar, mirror).

### 2.5 NotchNest (Satnam Singh)
- **MAS:** https://apps.apple.com/hk/app/id6747612321 (also seen as "NotchNest - Dynamic Dock" in some storefronts)
- **Price:** free with IAP of HK$18/mo, HK$118/yr or HK$88 lifetime. https://apps.apple.com/hk/app/id6747612321
  - In USD, $2.99/mo or $14.99 lifetime per round-ups. https://notchable.com/blog/best-mac-notch-apps-2026
- **Version:** 1.2.7 (Dec 2026); macOS 14.0+; not enough ratings to show. https://apps.apple.com/hk/app/id6747612321
- **Features:** Spotify and Apple Music, File-Tray, clipboard history, Pomodoro, AirDrop, Calendar, camera mirror, notes, a mini game. https://apps.apple.com/app/id6747612321
- **Non-notch and multi-display:** floats on notchless screens and on any display, external monitors included. https://apps.apple.com/hk/app/id6747612321

### 2.6 DynamicLake Pro (Aviorrok)
- **Distribution:** sold on dynamiclake.com (copyright "Aviorrok"); no App Store mention. https://www.dynamiclake.com/
  - FavTray says it is sold via Gumroad. https://favtray.com/blog/dynamic-island-for-mac-notch-apps
- **Price:** one-time, but figures vary:
  - $16.90 for 3 Macs, no free plan (May 2026). https://makerstack.co/reviews/dynamiclake-review/
  - $13.99 for 3 Macs. https://notchy.dev/best-mac-notch-apps/
  - $12.90. https://favtray.com/blog/dynamic-island-for-mac-notch-apps
  - A free "Playground" edition. https://notchable.com/blog/best-mac-notch-apps-2026
- **Features:** DynaMusic, DynaClip/DynaDrop file handling, AirDrop, DynaGlance (calendar and weather), notifications (iMessage, WhatsApp, Slack…), DynaCall (FaceTime), DynaConnect (AirPods), timer, plugin market, Liquid Glass styling. https://www.dynamiclake.com/
- **Non-notch and multi-display:** floats on Macs without a notch and supports external monitors. https://makerstack.co/reviews/dynamiclake-review/
- **Permissions:** needs Accessibility and Notification permissions. https://thesweetbits.com/tools/dynamiclake-review/
  - Reading other apps' notifications is not possible in a sandboxed app (an inference, not a sourced fact).
- **Cons:** no free trial; overlays can conflict with full-screen apps and games. https://makerstack.co/reviews/dynamiclake-review/

### 2.7 MediaMate (Wouter Hennen)
- **Price:** €6.99 on Gumroad. https://wouter01.gumroad.com/l/mediamate
  - "not currently for sale" (Dec 2026). https://notchy.dev/best-mac-notch-apps/
  - Freemium with a limited free version. https://alternativeto.net/software/mediamate/about
- **Distribution:** Gumroad and Homebrew (`brew install --cask mediamate`); no App Store mention. https://alternativeto.net/software/mediamate/about
- **Features:** replaces the volume, display-brightness and keyboard-brightness HUDs; Now Playing HUD; works with Apple Music, Spotify and Chrome; external displays via Lunar/BetterDisplay. https://alternativeto.net/software/mediamate/about
- **Requirements:** macOS 13+. https://wouter01.github.io/MediaMate
- **Status:** "crashes at launch on macOS 27 and its developer has been unresponsive." https://nextjs-tailwindcss-blog-template-main.vercel.app/blogs/best-notch-apps-macbook (low credibility: **unverified**)

### 2.8 Atoll (Ebullioscopic)
- **License and traction:** GPL v3 (`LICENSE`); 5.2k stars, 361 forks. https://github.com/Ebullioscopic/Atoll
- **Releases:** latest stable 2.3.3 (24 Jul 2026); beta 2.3.3-beta.3 (7 Sep 2026) adds a Spotify "Like" control via the Web API. https://github.com/Ebullioscopic/Atoll/releases
- **Features:** media for Apple Music, Spotify and Cider; Live Activities; battery HUDs; clipboard; timers; color picker; calendar; CPU/GPU/memory/network/disk stats; terminal tab; lock-screen widgets; file shelf. https://raw.githubusercontent.com/Ebullioscopic/Atoll/main/ReadMe.md
- **Requirements:** macOS 14+; "requires a MacBook with a notch." https://raw.githubusercontent.com/Ebullioscopic/Atoll/main/ReadMe.md
  - A no-notch island is in beta only. https://getdroppy.app/blog/best-mac-notch-apps-2026
- **Lineage:** credits boring.notch as its "foundational codebase." https://raw.githubusercontent.com/Ebullioscopic/Atoll/main/ReadMe.md
- **Distribution:** GitHub DMG. https://github.com/Ebullioscopic/Atoll
  - Notarized and on Homebrew. https://getdroppy.app/blog/best-mac-notch-apps-2026
  - No App Store listing.

### 2.9 NotchDrop (Lakr233)
- **License and traction:** MIT (`LICENSE`); 2.1k stars; not archived. https://github.com/Lakr233/NotchDrop
- **MAS:** $1.99, no IAP, macOS 13.0+, v2.11, no rating shown. The seller is listed as 子衎 王, not the GitHub author's name. https://apps.apple.com/app/notchdrop/id6529528324
- **Features:** file drop zone in the notch, AirDrop, auto-delete after 1 day, works with menu-bar managers. https://github.com/Lakr233/NotchDrop
- **Note:** a separate, unrelated "NotchDrop" (notchdrop.com) exists, free with Pro from $15. https://notchable.com/blog/best-mac-notch-apps-2026

### 2.10 NotchBox (TinFine)
- **MAS:** free, Pro IAP $7.99, macOS 13+, not enough ratings to show. https://apps.apple.com/au/app/id6737410946
  - Others cite $4.99 Pro. https://notchy.dev/best-mac-notch-apps/
- **Features:** album art, file storage with AirDrop, browser, Pomodoro/timers, camera mirror, network charts, clipboard, calendar, launcher, notes. https://apps.apple.com/au/app/id6737410946
- **Media:** Apple Music and Spotify, plus Safari playback for YouTube, YouTube Music, Spotify Web and Amazon Music. A user review says Roon and Qobuz can't be controlled. https://apps.apple.com/au/app/id6737410946

### 2.11 Other Mac App Store notch apps
- **NotchBuddy:** free; Pro $1.99/mo or $9.99/$14.99 lifetime; macOS 14+. Music, Spotify and Safari/Chrome extensions; file shelf; clipboard; AI usage; dev dashboard. "Built for multi-display setups and Macs with or without a notch." https://apps.apple.com/app/id6768144549
- **NotchThings:** free plus $6.99 lifetime; macOS 15.6+. Music and per-app volume mixer, AirDrop shelf, clipboard, timers, stats, AI usage. Display picker and follow-cursor option. https://apps.apple.com/us/app/notchthings/id6762610441
- **Perch (Dynamic Notch Island):** free; $3.99/mo, $14.99/yr, $24.99 or $49.99 lifetime; macOS 13+. Music, weather, camera, calendar, timer, clipboard, file tray. Works on non-notched Macs. https://apps.apple.com/app/perch/id6742724228
- **NotchPulse:** free; $0.29/mo, $2.49/yr, $5.99 lifetime; macOS 14+. Widget dashboard (music, weather, battery, calendar, clipboard), browser. https://apps.apple.com/app/id6762262716
- **Notchkin:** $4.99; macOS 14+. Notes app in the notch; v2.0 opens on the active screen. https://apps.apple.com/app/id6773256913
  - Also on Setapp. https://setapp.com/apps/notchnook (page lists Notchkin)
- **NotchBrowser:** $3.99; a browser panel from the notch; runs on notchless Macs as a black bar. https://apps.apple.com/app/id6760988979
- **Hide My Notch:** $9.99 (heytopia), a notch hider. https://apps.apple.com/us/app/id1591442999
- **Ratings:** none of these show enough ratings for an overview. The App Store side of this category has many entrants but little proven traction.

### 2.12 MacNotch, Droppy, Notchy (direct or Setapp)
- **MacNotch:**
  - On Setapp: 92% from 51 ratings; macOS 14+; v2.0.0. Media from Spotify, Music, YouTube and browsers; calendar; Pomodoro; Reminders; widgets; AI translate; file actions (AirDrop, zip). https://setapp.com/apps/macnotch
  - Vendor price: $22.99 one-time or $3.99/mo, 3 Macs, 14-day trial. https://macnotch.io/compare/best-mac-notch-apps
  - Recent Setapp reviews (Sep–Dec 2026): lag on an M2 Air, "writing too much data to my SSD," freezes at launch, an external-display setting reset after restart, "Not workin after latest update." https://setapp.com/apps/notchnook/customer-reviews (this URL now serves MacNotch reviews)
- **Droppy:**
  - $9.99 one-time, 2 Macs, 3-day trial; macOS 14+; Intel and Apple silicon; signed and notarized; floating island on notchless or external displays. https://getdroppy.app/blog/best-mac-notch-apps-2026 (vendor)
  - Features: lyrics, file tray, OCR clipboard, coding-agent monitor, local MCP server, 55+ add-ons. https://alternativeto.net/software/droppy-for-macos/about/
- **Notchy:**
  - $24.99 one-time, 7-day trial, sold direct. https://notchy.dev/best-mac-notch-apps/ (vendor)
  - Product Hunt calls it "the free, native macOS notch app"; 2.0 launched 29 Nov 2026. https://www.producthunt.com/products/notchy
  - The price is in conflict: unverified.

### 2.13 TopNotch
- Two different things share the name:
  - The well-known free TopNotch hides the notch by blacking out the menu bar. https://notchable.com/blog/best-mac-notch-apps-2026
  - github.com/chwzr/TopNotch is a 1-star AGPLv3 widget project. https://github.com/chwzr/TopNotch
- **Not a direct competitor.**

### 2.14 "NotchBook"
- No app by this name was found. The Mac Observer article titled "NotchBook vs Alcove" discusses NotchNook throughout, so the name appears to be a typo. https://www.macobserver.com/tips/round-ups/notchbook-vs-alcove-what-macbook-notch-app-is-actually-worth-using-in-2026/

## 3. App Store and private-API observations

- **Direct-only (no MAS):** NotchNook, Alcove, boring.notch, Atoll, DynamicLake, MediaMate, Droppy, Notchy, MacNotch (Setapp/direct).
  - Every high-traction product in the category is direct-only.
  - Their features suggest unsandboxed techniques:
    - system HUD replacement (intercepting volume and brightness keys, usually with Accessibility or an event tap)
    - reading other apps' notifications
    - universal Now Playing through private MediaRemote
- **Documented private-API use:** boring.notch bundles mediaremote-adapter. https://github.com/TheBoredTeam/boring.notch
  - The adapter reaches private MediaRemote through `/usr/bin/perl` because Apple broke direct loading in macOS 15.4. https://github.com/ungive/mediaremote-adapter
  - ILoveNotch's direct build uses the same adapter. https://github.com/niyamvora/ILoveNotch
- **What sandboxed MAS apps actually ship:**
  - Apple Music and Spotify control (ILoveNotch, NotchNest, NotchBox, NotchBuddy), and browser players only through Safari/Chrome extensions (NotchBox, NotchBuddy).
  - File shelf plus AirDrop, calendar, camera mirror, clipboard, timers.
  - None of the MAS apps advertises system HUD replacement.
  - ILoveNotch explicitly removed AI usage, agents and per-app volume from its MAS build because of the sandbox. https://niyamvora.github.io/ILoveNotch/
- **WWDC26 "Now Playing" framework:** it is for *publishing* your own app's media session. The session does not mention a public macOS API for reading other apps' Now Playing. https://developer.apple.com/videos/play/wwdc2026/312/?time=0

## 4. How crowded is it?

- **Very crowded.** I found about 35 distinct notch apps. Three vendors (Notchable, FavTray, Notchy) independently publish 14–21-app comparisons. https://notchable.com/blog/best-mac-notch-apps-2026 https://favtray.com/blog/dynamic-island-for-mac-notch-apps https://notchy.dev/best-mac-notch-apps/
  - The HN analysis of ILoveNotch also calls the category crowded. https://hnshowcase.com/post/50588088/ilovenotch-2-0-an-open-source-mac-notch-app-with-a-telepromp
- **Price bands:**
  - Free, open source: boring.notch, Atoll, NotchDrop source, ILoveNotch, MewNotch.
  - $1.99–$7.99 on MAS: NotchDrop, ILoveNotch, Notchkin, NotchThings, NotchBox Pro.
  - $10–$25 one-time direct: Droppy, Alcove, DynamicLake, NotchNook, MacNotch, Notchy.
  - About $2–$4/month subscriptions: NotchNook, MacNotch, NotchNest, Perch.
- **The gap:** the App Store side has many entrants, but none with visible ratings. The polished, trusted players are all outside the store. A well-built, sandbox-honest App Store app competes mainly with low-traction indie listings, not with NotchNook or Alcove directly.
  - This is an inference from the listings above. Download numbers are not public.
