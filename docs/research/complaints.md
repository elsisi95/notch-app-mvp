# What users complain about in macOS notch apps (December 2026)

Research date: 12 Dec 2026. Apps covered: NotchNook, Alcove, boring.notch, Atoll, NotchNest, DynamicLake, MediaMate, NotchDrop, Perch, NotchBox, Notchy, Bartender Pro (notch features) and others named in passing.

## Method and limits

- **GitHub** (REST search API via `gh api`): boring.notch (954 issues, 11.6k stars, GPL-3.0), Atoll (429 issues, 5.5k stars), NotchDrop (52 issues, 2.1k stars, MIT). Counts below are issue *titles or bodies* matching a keyword, so they are approximate and include some duplicates and feature requests. Upvote figures are GitHub 👍 reactions.
- **Store and review sites:** Setapp customer reviews (NotchNook / MacNotch page, 51 ratings), Mac App Store pages (NotchNest, Perch, NotchBox, NotchDrop), Product Hunt, AlternativeTo.
- **Press and forums:** MacStories, Digital Trends, MacRumors forums, Keyboard Maestro forum, Mac Observer, MacUpdate.
- **Reddit:** direct Reddit search was not available to this tool (searches restricted to reddit.com were rejected). Reddit threads were read through public read-only mirrors (redlib); those links point to the mirror, and the original thread ID is given. Reddit coverage is therefore **thin** and under-counted.
- Several "best notch apps" pages are written by competing vendors (Seam, OneNotch, Notchy). They are used only for prices and for what they admit about themselves, and are flagged where used.
- NotchNook, Alcove, boring.notch, Atoll, DynamicLake, MediaMate and Notchy are sold **outside** the Mac App Store as far as these sources show; App Store reviews exist only for smaller apps (NotchNest, Perch, NotchBox, NotchDrop).

## Market snapshot (for context)

| App | Price (as reported) | Distribution | Source |
|---|---|---|---|
| NotchNook | $25 one-time or $3/mo (older); now Classic $15 / Pro $19 one-time, or $2–3/mo | Direct + Setapp | [Digital Trends](https://tech.yahoo.com/computing/articles/macbook-notch-redeemed-130056005.html), [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026), [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026) |
| Alcove | $12.99–$14.99 one-time | Direct | [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026), [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026) |
| boring.notch | Free, GPL-3.0 | GitHub / Homebrew, unsigned | [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026) |
| Atoll | Free, GPL-3.0 | GitHub | [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026) |
| NotchNest | Free; $14.99 lifetime, $2.99/mo, $14.99/yr | **Mac App Store** | [App Store](https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12) |
| Perch | Freemium, Pro upsell; 4.5★ from 257 ratings | **Mac App Store** | [App Store reviews](https://apps.apple.com/us/app/dynamic-notch-island-perch/id6742724228?mt=12&see-all=reviews&platform=mac) |
| NotchBox | Free; Pro $7.99 | **Mac App Store** | [App Store](https://apps.apple.com/au/app/notchbox-easier-drag-drop/id6737410946?mt=12) |
| NotchDrop | $1.99 (MIT source on GitHub) | **Mac App Store** | [App Store](https://apps.apple.com/app/notchdrop/id6529528324) |
| MediaMate | ~$9 / €7 one-time | Direct (Gumroad) | [MacStories](https://www.macstories.net/reviews/notchnook-and-mediamate-two-apps-to-add-a-dynamic-island-to-the-mac/) |
| DynamicLake Pro | $13.99 one-time | Direct | [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026) |
| Notchy | $24.99 one-time | Direct / Homebrew | [notchy.dev (vendor)](https://notchy.dev/reviews/) |
| MacNotch | $22.99 one-time or $3.99/mo | Direct + Setapp | [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026) |
| Also listed: Droppy ($9.99), Seam ($19.90), OneNotch (free / $9.99), TopNotch (free), Peninsula, NotchPad, Bartender Pro notch widgets (subscription) | | | [Seam blog](https://getseam.app/blog/best-mac-notch-apps-2026), [OneNotch blog](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026), [MacRumors](https://forums.macrumors.com/threads/bartender-pro-brings-widgets-clipboard-and-file-storage-to-the-macbook-notch.2482292/page-2) |

That is 20+ products, two of them free and open source with large followings.

---

## Complaint themes

Counts: "distinct sources" = separate reviews, issues, threads or articles found that raise the theme. GitHub keyword totals are given separately because they are approximate.

### 1. Now Playing / music reliability (Spotify, Apple Music, other players)
**Distinct sources: 16. Top upvotes: 54 (the most-upvoted issue in boring.notch). Apps: boring.notch, Atoll, NotchNest, Perch, NotchBox, NotchNook, BetterTouchTool.**

- The single most-upvoted boring.notch issue: music metadata and artwork stopped after macOS 15.4 — 54 👍, 58 comments. "Music which is currently playing in spotify not shown above." — [boring.notch #417](https://github.com/TheBoredTeam/boring.notch/issues/417); duplicate [#434](https://github.com/TheBoredTeam/boring.notch/issues/434) (6 👍).
- Root cause: macOS 15.4 blocked third-party reads of the private MediaRemote "Now Playing" API. "macOS 15.4 doesn't allow third party apps to access the system's "Now Playing" information anymore." — [Keyboard Maestro forum, quoting BetterTouchTool notes, 31 Mar 2025](https://forum.keyboardmaestro.com/t/beware-upgrading-to-macos-15-4-if-you-need-now-playing-data/40285); developer thread: [r/swift via mirror](https://reddit.birdcat.cafe/r/swift/comments/1jrj0wj/macos_154_update_broke_private_api_access_to_now).
- It broke again on macOS 26 for Apple Music: [boring.notch #779](https://github.com/TheBoredTeam/boring.notch/issues/779) (8 👍, 13 comments).
- App Store apps are limited: NotchNest reviewer: "Right now, I can only select Apple Music." The developer replied that macOS Now Playing access isn't possible for App Store apps. — [NotchNest, App Store](https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12)
- Requests for more players: Tidal [#717](https://github.com/TheBoredTeam/boring.notch/issues/717) (5 👍), Plexamp [#730](https://github.com/TheBoredTeam/boring.notch/issues/730) (4 👍), new source [#713](https://github.com/TheBoredTeam/boring.notch/issues/713) (7 👍), Cider [Atoll #449](https://github.com/Ebullioscopic/Atoll/issues/449); Roon/Qobuz: "more music player integrations would be greatly appreciated" — [NotchBox, App Store](https://apps.apple.com/au/app/notchbox-easier-drag-drop/id6737410946?mt=12).
- Wrong source shown: "I find it distracting when it shows my current media on my browser/YouTube as well" — [boring.notch #110](https://github.com/TheBoredTeam/boring.notch/issues/110) (5 👍); also [#888](https://github.com/TheBoredTeam/boring.notch/issues/888).
- Spotify-specific breakage: [#584](https://github.com/TheBoredTeam/boring.notch/issues/584), [#571](https://github.com/TheBoredTeam/boring.notch/issues/571), [#614](https://github.com/TheBoredTeam/boring.notch/issues/614) "I cannot pause Spotify", like button [#929](https://github.com/TheBoredTeam/boring.notch/issues/929).
- Perch: "sometimes doesn't pop up the menu until I paused my music." — [Perch, App Store](https://apps.apple.com/us/app/dynamic-notch-island-perch/id6742724228?mt=12&see-all=reviews&platform=mac). AlternativeTo's summary of NotchNook notes "no support for some media apps" — [AlternativeTo](https://alternativeto.net/software/notchnook/about).
- GitHub keyword counts (boring.notch titles): "spotify" 26, "apple music" 22, "youtube" 22; "spotify not working" anywhere: 28.

### 2. Hover, open/close animation and false triggers
**Distinct sources: 15+. Upvotes: ~100 across the animation complaints alone. Apps: boring.notch, Atoll, NotchNook, NotchBox, Notchy.**

- A new "wobbly" open/close animation drew five separate issues: [#364](https://github.com/TheBoredTeam/boring.notch/issues/364) (26 👍), [#335](https://github.com/TheBoredTeam/boring.notch/issues/335) (21 👍), [#350](https://github.com/TheBoredTeam/boring.notch/issues/350) (21 👍), [#303](https://github.com/TheBoredTeam/boring.notch/issues/303) (15 👍), [#316](https://github.com/TheBoredTeam/boring.notch/issues/316) and [#325](https://github.com/TheBoredTeam/boring.notch/issues/325) (7 👍 each); stutter on open [#341](https://github.com/TheBoredTeam/boring.notch/issues/341) (12 👍).
- Bouncing open/closed: "moving the mouse to the notch area very quickly… triggers a rapid open-and-close cycle." — [Atoll #457](https://github.com/Ebullioscopic/Atoll/issues/457); again in [Atoll #681](https://github.com/Ebullioscopic/Atoll/issues/681); hover lag [Atoll #624](https://github.com/Ebullioscopic/Atoll/issues/624).
- Unreliable activation: "Activating the notch area can be a little hit or miss." — [Setapp review, Nov 2026](https://setapp.com/apps/notchnook/customer-reviews); "can't open on hover occasionally" [boring.notch #307](https://github.com/TheBoredTeam/boring.notch/issues/307).
- Too eager: a NotchBox reviewer finds hover-to-expand annoying and asks for click or long-press — [NotchBox, App Store](https://apps.apple.com/au/app/notchbox-easier-drag-drop/id6737410946?mt=12). Notchy's own FAQ lists "hover-to-open triggering too easily" among its most common complaints — [notchy.dev (vendor)](https://notchy.dev/reviews/).
- Crashes on hover: [#304](https://github.com/TheBoredTeam/boring.notch/issues/304), [#440](https://github.com/TheBoredTeam/boring.notch/issues/440), [#720](https://github.com/TheBoredTeam/boring.notch/issues/720) (12 comments).
- GitHub keyword counts: boring.notch titles with "hover" 17; Atoll issues mentioning "hover" 41.

### 3. Full-screen apps and video
**Distinct sources: 12. Upvotes: ~30. Apps: boring.notch, NotchNook, Alcove, Atoll.**

- "I want the ability to hide the media icon and the sound icons in fullscreen and on external displays." — [boring.notch #119](https://github.com/TheBoredTeam/boring.notch/issues/119) (14 👍); streaming-specific [#239](https://github.com/TheBoredTeam/boring.notch/issues/239) (5 👍); not hiding [#663](https://github.com/TheBoredTeam/boring.notch/issues/663), [#1763](https://github.com/TheBoredTeam/boring.notch/issues/1763); playback animation in full screen [#60](https://github.com/TheBoredTeam/boring.notch/issues/60).
- Interference with macOS full-screen chrome: the menu-bar strip "becomes stuck even if the notch minimizes" — [#1359](https://github.com/TheBoredTeam/boring.notch/issues/1359); window controls persist [#814](https://github.com/TheBoredTeam/boring.notch/issues/814).
- NotchNook: "the Now Playing preview is always visible on top of fullscreen apps." — [MacStories, Aug 2024](https://www.macstories.net/reviews/notchnook-and-mediamate-two-apps-to-add-a-dynamic-island-to-the-mac/)
- Alcove, lost sale: "The reason I don't pay for it is the lack of automatically hiding during full screen video" — [r/macapps thread 1jhktyp via mirror](https://axebps-redlib.hf.space/r/macapps/comments/1jhktyp/alcove_question).
- GitHub keyword counts (boring.notch titles): "fullscreen" 11, "full screen" 7.

### 4. External monitors and multiple displays
**Distinct sources: 16. Upvotes: ~35. Apps: boring.notch, Atoll, NotchNook, Alcove, NotchDrop.**

- Option to disable on external displays: [boring.notch #247](https://github.com/TheBoredTeam/boring.notch/issues/247) (8 👍); choose the display [#74](https://github.com/TheBoredTeam/boring.notch/issues/74) (6 👍).
- Wrong screen: "notch moves to screen one and I have to move it back manually from settings, on every screen wake up" — [#348](https://github.com/TheBoredTeam/boring.notch/issues/348) (3 👍); out of place after lid close [#352](https://github.com/TheBoredTeam/boring.notch/issues/352) (6 👍, 11 comments).
- Fake notch looks wrong on monitors: "it always looks like a notch – even on an external display." — [MacStories](https://www.macstories.net/reviews/notchnook-and-mediamate-two-apps-to-add-a-dynamic-island-to-the-mac/); request for an island style on monitors [boring.notch #988](https://github.com/TheBoredTeam/boring.notch/issues/988); Alcove has no thin-bar mode for a home monitor — [r/macapps 1jhktyp via mirror](https://axebps-redlib.hf.space/r/macapps/comments/1jhktyp/alcove_question).
- Hide-on-external broken: "The Notch and Dynamic Island only hide after being expanded first." — [Atoll #487](https://github.com/Ebullioscopic/Atoll/issues/487); [Atoll #338](https://github.com/Ebullioscopic/Atoll/issues/338); setting resets after restart — [Setapp review (Portuguese), Sep 2026](https://setapp.com/apps/notchnook/customer-reviews).
- NotchDrop: [#9 "Cannot use with an external display"](https://github.com/Lakr233/NotchDrop/issues/9), [#26 hide on external monitor](https://github.com/Lakr233/NotchDrop/issues/26).
- External-display brightness HUD conflicts with BetterDisplay: [boring.notch #943](https://github.com/TheBoredTeam/boring.notch/issues/943) (4 👍, 17 comments), [Atoll #147](https://github.com/Ebullioscopic/Atoll/issues/147).
- GitHub keyword counts: boring.notch titles "external display" 8 + "external monitor" 9; Atoll issues mentioning external display/monitor 45.

### 5. CPU, battery, memory and disk use
**Distinct sources: 17. Upvotes: low per issue (max 4), but the widest spread across apps. Apps: NotchNook, boring.notch, Atoll, Perch, MacNotch, Notchy, Bartender.**

- "the battery drains too much 5% an hour idle" — [boring.notch #338](https://github.com/TheBoredTeam/boring.notch/issues/338) (4 👍); "insanely high 12 hr Power value" on an M4 Air — [#1260](https://github.com/TheBoredTeam/boring.notch/issues/1260) (11 comments); "laptop was getting really hot… even if nothing is playing" — [#1607](https://github.com/TheBoredTeam/boring.notch/issues/1607).
- Atoll: "draining my battery by 20% in less than a hour" — [Atoll #641](https://github.com/Ebullioscopic/Atoll/issues/641) (12 comments).
- NotchNook: a MacRumors user traced lost MacBook Air battery life to it; the developer advised rolling back "if you do face huge CPU usage and/or battery draining too fast" — [MacRumors](https://forums.macrumors.com/threads/notchnook.2463695/). "it hangs all the damn time and slows my Mac to a crawl" — [r/macapps 1jhktyp via mirror](https://axebps-redlib.hf.space/r/macapps/comments/1jhktyp/alcove_question/mjao6kh/?context=3). "terrible battery performance" — [Product Hunt](https://www.producthunt.com/products/notchnook/reviews).
- Setapp (NotchNook/MacNotch page): "My machine is suddenlyh very laggy when this is running." and "This app was writing too much data to my SSD." — [Setapp reviews, Sep and Nov 2026](https://setapp.com/apps/notchnook/customer-reviews).
- Memory: 336 MB — [boring.notch #1637](https://github.com/TheBoredTeam/boring.notch/issues/1637) (8 comments).
- Disk: dropped files cached and never cleaned, "boringNotch.app at 14.63 GB" — [#1744](https://github.com/TheBoredTeam/boring.notch/issues/1744); "60 GB cache in just 3 months" — [#772](https://github.com/TheBoredTeam/boring.notch/issues/772).
- Perch: "super laggy and took several seconds to display any information." — [App Store](https://apps.apple.com/us/app/dynamic-notch-island-perch/id6742724228?mt=12&see-all=reviews&platform=mac). Notchy's FAQ admits "occasional lag on some Macs" — [notchy.dev (vendor)](https://notchy.dev/reviews/).
- Philosophy: "extra resources are squandered" (prefers to run lean) — [MacRumors, Bartender notch thread](https://forums.macrumors.com/threads/bartender-pro-brings-widgets-clipboard-and-file-storage-to-the-macbook-notch.2482292/page-2).
- GitHub keyword counts: boring.notch issues matching battery drain/CPU/energy 45 (titles with "battery" 22, some are battery-widget requests); Atoll CPU/battery/energy 33.

### 6. Stability: disappears after sleep, breaks after updates, unresponsive developers
**Distinct sources: 11. Apps: boring.notch, Atoll, NotchNest, NotchNook/MacNotch, Alcove, DynamicLake.**

- "the notch is not there and nothing happens when I open the app again" after long sleep — [boring.notch #336](https://github.com/TheBoredTeam/boring.notch/issues/336) (45 comments); wrong position after wake on M3 Air [#283](https://github.com/TheBoredTeam/boring.notch/issues/283).
- "sometimes it stops working and when I try to make it come back it's straight gone." — [NotchNest, App Store](https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12)
- "Not workin after latest update" and "Gets stuck during openning often" — [Setapp, Nov–Dec 2026](https://setapp.com/apps/notchnook/customer-reviews).
- Alcove: "It doesn't quite work on the latest update and the dev is MIA"; DynamicLake: "It's just a buggy mess." — [r/macapps 1jhktyp via mirror](https://axebps-redlib.hf.space/r/macapps/comments/1jhktyp/alcove_question).
- Crash on lock/screensaver on macOS 27 — [Atoll #659](https://github.com/Ebullioscopic/Atoll/issues/659); can't click the macOS 27 menu-bar arrow — [boring.notch #1796](https://github.com/TheBoredTeam/boring.notch/issues/1796).
- Private-API fragility is admitted: Alcove "relies on private Apple APIs it can't promise will keep working" — [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026). See also theme 1.

### 7. Menu bar overlap and conflicts with menu-bar managers
**Distinct sources: 10. Apps: boring.notch, Atoll, NotchBox, NotchNook/MacNotch, NotchDrop.**

- Notch width hides menu-bar icons and can't be customised — [boring.notch #1703](https://github.com/TheBoredTeam/boring.notch/issues/1703); overlaps menu items [#1678](https://github.com/TheBoredTeam/boring.notch/issues/1678); menu-bar manager issues [#40](https://github.com/TheBoredTeam/boring.notch/issues/40); frozen menu bar [#226](https://github.com/TheBoredTeam/boring.notch/issues/226).
- "prevents items from appearing in the menu bar" — [Setapp review](https://setapp.com/apps/notchnook/customer-reviews); "an icon is covered by the notch which is kinda inconvenient" — [NotchBox, App Store](https://apps.apple.com/au/app/notchbox-easier-drag-drop/id6737410946?mt=12).
- Can't trigger alongside iBar — [Atoll #600](https://github.com/Ebullioscopic/Atoll/issues/600); NotchDrop's edge blocks clicks on Safari tabs — [NotchDrop #23](https://github.com/Lakr233/NotchDrop/issues/23); notch size slightly off physical notch — [#1760](https://github.com/TheBoredTeam/boring.notch/issues/1760), [#1699](https://github.com/TheBoredTeam/boring.notch/issues/1699), [#183](https://github.com/TheBoredTeam/boring.notch/issues/183).
- GitHub keyword count: boring.notch titles with "menu bar" 17.

### 8. Macs without a notch
**Distinct sources: 10. Apps: boring.notch, Atoll, Alcove, NotchDrop.**

- "Make it disappear on non-notched Macs" — [boring.notch #130](https://github.com/TheBoredTeam/boring.notch/issues/130); [#147](https://github.com/TheBoredTeam/boring.notch/issues/147), [#313](https://github.com/TheBoredTeam/boring.notch/issues/313), [#1176](https://github.com/TheBoredTeam/boring.notch/issues/1176), [#1293](https://github.com/TheBoredTeam/boring.notch/issues/1293), height controls have no effect [#1689](https://github.com/TheBoredTeam/boring.notch/issues/1689).
- NotchDrop originally refused to run: [#5 "You dont have a notch screen"](https://github.com/Lakr233/NotchDrop/issues/5).
- Atoll "needs a notched MacBook" — [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026); Alcove's non-notch support was "on its roadmap" — [r/macapps 1jhktyp via mirror](https://axebps-redlib.hf.space/r/macapps/comments/1jhktyp/alcove_question).
- GitHub keyword counts: boring.notch titles "non-notch" 9 + "no notch" 4.

### 9. Clutter, too many features, size and customisation
**Distinct sources: 11. Upvotes: ~15. Apps: NotchNook/MacNotch, boring.notch, Notchy, NotchNest.**

- "a bit cluttered with too many things, but has potential" — [Setapp](https://setapp.com/apps/notchnook/customer-reviews); Notchy's FAQ: "a learning curve because there are so many features" — [notchy.dev (vendor)](https://notchy.dev/reviews/); NotchNook "tries to do a lot, so it is less specialized" — [OneNotch blog (vendor)](https://www.tryonenotch.com/blog/best-mac-notch-apps-2026).
- Size: "resize the notch when its active instead of taking up half of the width of screen" — [Setapp](https://setapp.com/apps/notchnook/customer-reviews); width and height [boring.notch #300](https://github.com/TheBoredTeam/boring.notch/issues/300) (5 👍); smaller music widget [#1037](https://github.com/TheBoredTeam/boring.notch/issues/1037) (4 👍).
- Control over looks: no way to turn off the music glow — [NotchNest, App Store](https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12); widget arrangement by "repeatedly clicking arrows" — [Digital Trends](https://tech.yahoo.com/computing/articles/macbook-notch-redeemed-130056005.html); more customisation asked twice — [Product Hunt](https://www.producthunt.com/products/notchnook/reviews).
- Wants "permanently visible sneak peek" — [#797](https://github.com/TheBoredTeam/boring.notch/issues/797) (7 👍); transparent until hovered for clean screen recordings [#161](https://github.com/TheBoredTeam/boring.notch/issues/161).

### 10. Trust, install friction and permission asks
**Distinct sources: 11. Upvotes: ~20. Apps: boring.notch, Atoll, NotchNook, NotchDrop.**

- Unsigned build: boring.notch users must allow it manually; install guidance [#905](https://github.com/TheBoredTeam/boring.notch/issues/905) (4 👍), "why no Apple Developer account?" [#127](https://github.com/TheBoredTeam/boring.notch/issues/127) (3 👍), Homebrew [#37](https://github.com/TheBoredTeam/boring.notch/issues/37) (6 👍), [NotchDrop #18](https://github.com/Lakr233/NotchDrop/issues/18), [Atoll #306](https://github.com/Ebullioscopic/Atoll/issues/306).
- Unexplained permission prompts: "Starting Atoll requests access to Developer Tools. Which feature is this for" — [Atoll #280](https://github.com/Ebullioscopic/Atoll/issues/280); [#299](https://github.com/Ebullioscopic/Atoll/issues/299), [#480](https://github.com/Ebullioscopic/Atoll/issues/480) "This Issue is so annoying." Atoll setup has 6 permission prompts — [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026).
- NotchNook: no privacy policy (AlternativeTo summary) — [AlternativeTo](https://alternativeto.net/software/notchnook/about); trial asks for an email first — [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026).
- Confusion from App Store look-alikes: a user found an App Store app "with the same logo and function" charging £3.99 and asked "which one is the real one?" — [boring.notch #1794, Dec 2026](https://github.com/TheBoredTeam/boring.notch/issues/1794).
- Counter-signal: NotchNest on the App Store shows "Data Not Collected" — [App Store](https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12).

### 11. File shelf limits
**Distinct sources: 12. Upvotes: ~12. Apps: boring.notch, NotchNook, NotchDrop.**

- Can't add files [boring.notch #178](https://github.com/TheBoredTeam/boring.notch/issues/178) (4 👍); select all [#361](https://github.com/TheBoredTeam/boring.notch/issues/361) (3 👍); drop target too small [#1758](https://github.com/TheBoredTeam/boring.notch/issues/1758); drop in compact mode [#1774](https://github.com/TheBoredTeam/boring.notch/issues/1774); paste into shelf [#1716](https://github.com/TheBoredTeam/boring.notch/issues/1716); copies never cleaned up [#1744](https://github.com/TheBoredTeam/boring.notch/issues/1744).
- NotchDrop: can't move files from the island to a folder [#72](https://github.com/Lakr233/NotchDrop/issues/72); drags into WeChat fail [#32](https://github.com/Lakr233/NotchDrop/issues/32), [#48](https://github.com/Lakr233/NotchDrop/issues/48); files vanish with Snap To Grid [#37](https://github.com/Lakr233/NotchDrop/issues/37); configurable retention [#21](https://github.com/Lakr233/NotchDrop/issues/21).
- NotchNook tray "a little limited for now" — [Digital Trends](https://tech.yahoo.com/computing/articles/macbook-notch-redeemed-130056005.html); "more options for managing files through the Tray" — [Product Hunt](https://www.producthunt.com/products/notchnook/reviews); trouble removing files — [AlternativeTo](https://alternativeto.net/software/notchnook/about).

### 12. Pricing, subscriptions and upsells
**Distinct sources: 6. Apps: Perch, Bartender, NotchNook, Alcove.**

- "shows you an option to upgrade to the pro version in the center of the notch." — [Perch, App Store](https://apps.apple.com/us/app/dynamic-notch-island-perch/id6742724228?mt=12&see-all=reviews&platform=mac)
- Bartender's notch features: "literally Notchnook, just on a subscription instead of a 1-time purchase"; "not paying $15 a year to introduce more bugs" — [MacRumors](https://forums.macrumors.com/threads/bartender-pro-brings-widgets-clipboard-and-file-storage-to-the-macbook-notch.2482292/page-2).
- NotchNook monthly costs more than lifetime after about 7 months; Pro needs Apple silicon — [Seam blog (vendor)](https://getseam.app/blog/best-mac-notch-apps-2026). Alcove "slightly more expensive" — [MacUpdate (affiliate)](https://www.macupdate.com/comparisons/notchnook-vs-alcove-whats-the-best-macbook-notch-app-in-2026).
- Price itself is rarely the complaint; people refuse to pay when a basic behaviour is missing (see the Alcove full-screen quote in theme 3).

### Emerging request: notch as a status surface for AI coding agents
Not a complaint, but a strong pull: vibe-notch (2.5k stars), MioIsland, Vibe Island and AgentNotch all show Claude Code / Codex status in the notch (`gh api search/repositories`, Dec 2026). Atoll's most-upvoted request is terminal-permission prompts in the island — [Atoll #390](https://github.com/Ebullioscopic/Atoll/issues/390) (4 👍), plus [#539](https://github.com/Ebullioscopic/Atoll/issues/539); boring.notch [#1768](https://github.com/TheBoredTeam/boring.notch/issues/1768). This niche is itself filling up fast and mostly needs non-sandboxed access to local processes, so it fits poorly with the App Store.

---

## Ranked gaps (strength of evidence)

Ranking weighs distinct sources across different apps first, then GitHub upvotes.

| Rank | Gap | Distinct sources | Upvote signal | Apps hit |
|---|---|---|---|---|
| 1 | **Reliable media info and controls** that survive macOS updates, and pick the right source (Spotify / Apple Music, not a YouTube preview) | 16 | 54 + 8 + 7 + 6 + 5 + 5 + 4 (top issue in the biggest repo) | boring.notch, Atoll, NotchNest, Perch, NotchBox, NotchNook |
| 2 | **Correct behaviour in full screen and on multiple / external displays** (auto-hide in full-screen video, stay on the chosen screen, island style on monitors, settings that persist) | 28 (12 full screen + 16 displays) | ~65 combined | boring.notch, Atoll, NotchNook, Alcove, NotchDrop |
| 3 | **Low idle CPU, battery, memory and disk footprint** | 17 | low per issue (max 4), but present for nearly every app | NotchNook, boring.notch, Atoll, Perch, MacNotch, Notchy |
| 4 | **Calm, predictable hover and animation** (no bouncing, no false opens, optional click-to-open, option to turn effects off) | 15+ | ~100 on animation issues | boring.notch, Atoll, NotchNook, NotchBox, Notchy |
| 5 | **Stability after sleep, wake and OS updates** (no private-API breakage, app doesn't vanish) | 11 | 45 comments on one issue | boring.notch, Atoll, NotchNest, NotchNook/MacNotch, Alcove, DynamicLake |
| 6 | Not covering the menu bar; respecting menu-bar managers | 10 | low | boring.notch, Atoll, NotchBox, NotchNook/MacNotch, NotchDrop |
| 7 | Trust: signed, explained permissions, no surprise prompts, clear privacy | 11 | ~20 | boring.notch, Atoll, NotchNook |
| 8 | Focused, uncluttered, resizable panel | 11 | ~15 | NotchNook/MacNotch, boring.notch, Notchy |
| 9 | Non-notch Mac support | 10 | low | boring.notch, Atoll, Alcove, NotchDrop |
| 10 | File shelf polish (bigger drop target, real move/copy, automatic cleanup) | 12 | ~12 | boring.notch, NotchNook, NotchDrop |
| 11 | Fair pricing, no in-notch upsell | 6 | n/a | Perch, Bartender, NotchNook |

Note: by upvotes alone, hover/animation (rank 4) beats themes 2 and 3, but those upvotes come mostly from one boring.notch release. Ranks 2 and 3 are spread across more apps and sources, so they rank higher here.

## Is the market too crowded?

**Yes, for a general-purpose "dynamic island for Mac".** There are 20+ products, two free open-source apps with big followings (boring.notch 11.6k stars, Atoll 5.5k), and paid apps from about $8 to $25 one-time. A new paid app with the usual feature list (music + shelf + calendar + HUDs) would compete on price against free and on features against NotchNook, and would likely lose on both.

**What looks underserved:** a **Mac App Store, sandboxed, "quiet and correct" notch utility.** The evidence:

- The well-known apps are all sold outside the App Store, and several depend on private APIs that macOS keeps breaking (themes 1 and 6). App Store notch apps exist (NotchNest, Perch, NotchBox, NotchDrop), but they are small, and their reviews show the same performance, upsell and music limits.
- The complaints that cut across most apps are not missing features but **behaviour**: full screen, multiple displays, idle battery, hover predictability, surviving sleep and updates (ranks 2–5). An app that wins on "never gets in the way, never drains battery, never breaks after an update" addresses the most common reasons people give for uninstalling or refusing to pay.
- Trust signals matter to some users (unsigned builds, unexplained permission prompts, App Store look-alike confusion, "Data Not Collected" privacy label).

**Main risk for that niche:** inside the sandbox, system-wide Now Playing isn't available. The NotchNest developer says App Store apps can't read it and offers Apple Music only. Spotify and Apple Music control from a sandboxed app would have to go through Apple Events / scripting entitlements, and that needs separate verification against App Store Review Guidelines before committing. If only those two players work, say so honestly in the listing, because "my player isn't supported" is a frequent complaint (theme 1).
