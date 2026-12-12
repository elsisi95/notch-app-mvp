# App Store rules check: sandboxed macOS notch utility

Researched 12 Dec 2026. Target: Swift, SwiftUI + AppKit, macOS 14+, Mac App Store, sandboxed, public APIs only.

Labels used below:
- **[Verified]**: an Apple or Spotify primary source says it.
- **[Inferred]**: follows from primary sources or from live App Store listings, but nobody states it outright.
- **[Unverified]**: community reports only, or not yet tested. Must be tested on a real Mac or a GitHub Actions macOS runner.

## Summary verdict table

| # | Question | Verdict | Mechanism | App Review risk |
|---|---|---|---|---|
| 1 | Control and read Apple Music | **Allowed with conditions** | Apple Events (ScriptingBridge or NSAppleScript) + `com.apple.security.scripting-targets` for `com.apple.Music` + `NSAppleEventsUsageDescription`. Observe `com.apple.Music.playerInfo` distributed notification. | Low. Scripting-targets is Apple's preferred mechanism. Watch for macOS 26 Music scripting bugs. |
| 2 | Control Spotify | **Allowed with conditions (one temporary exception)** | Spotify's dictionary declares **no access groups**, so the only route is `com.apple.security.temporary-exception.apple-events` = [`com.spotify.client`], justified in App Store Connect. Read `artwork url` (needs `network.client`). Spotify Web API is **not a viable alternative** for a new indie app (5-user cap without a registered business; playback control needs Premium). | **Medium.** Apple DTS says App Review "rarely approves" temporary exceptions, but at least six current Mac App Store apps control Spotify (Sleeve, NotchNest, NotchBar, NotchVinyl, NotchBox, Spotica Menu). Ship Spotify so that a rejection of that one entitlement doesn't block the release. |
| 3 | MediaRemote (system Now Playing) | **Not allowed** | Private framework. Since macOS 15.4 it is also gated by an entitlement that third-party processes lack. | Violates 2.5.1, so rejection is certain. The perl-adapter workaround also uses the private framework. |
| 4 | Borderless panel over the notch | **Allowed** | `NSPanel` (borderless, non-activating), level `.statusBar` or above, `collectionBehavior` `[.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]`. Detect the notch with `NSScreen.safeAreaInsets` and `auxiliaryTopLeftArea`/`auxiliaryTopRightArea` (public, macOS 12+). | Low. Several notch apps are live on the Mac App Store. Avoid copying Apple's "Dynamic Island" look and name (5.2.5, trademark). |
| 5 | Hover without Accessibility | **Allowed** | `NSTrackingArea` on the app's own transparent notch window needs no permission. A global monitor for **mouse** events doesn't need Accessibility; only key events do. | Low. Never request Accessibility for hover. |
| 6 | File shelf, drag in and out, persistence | **Allowed** | Dropped URLs get a sandbox extension. Create a `.withSecurityScope` bookmark during the drop and store it. Entitlements: `com.apple.security.files.user-selected.read-write` and `com.apple.security.files.bookmarks.app-scope`. Alternative: copy into the container. | Low. |
| 7 | Launch at login | **Allowed with conditions** | `SMAppService.mainApp.register()` (macOS 13+), only after the user switches it on. Off by default. | Low if opt-in. Auto-enabling it breaks 2.4.5(iii). |
| 8 | Other 2.4.5 / 2.5 traps | See section 8 | No Accessibility-based HUD replacement, no private APIs, no Dock icon by default (`LSUIElement`), no third-party brand marks in the app icon or name, the app must have enough utility (4.2), and no confusion with Apple UI (5.2.5). | Low to medium, depending on design choices. |

---

## 1. Apple Music (Music.app)

**Verdict: allowed with conditions.**

**Mechanism**
- A sandboxed app can't send Apple Events to other apps unless it has a `scripting-targets` entitlement or an `apple-events` temporary exception. Scripting-targets is preferred. It asks for a named "access group" inside the target app's scripting dictionary. [Verified] https://developer.apple.com/library/archive/qa/qa1888/_index.html
- Music's access groups, as listed from `sdef /System/Applications/Music.app` in a developer forum question: `com.apple.Music.device`, `com.apple.Music.user-interface`, `com.apple.Music.playback`, `com.apple.Music.playerInfo`, `com.apple.Music.library.read`, `com.apple.Music.library.read-write`, `com.apple.Music.podcast`. [Verified that the names are in the sdef, via a developer's sdef dump; there is no Apple staff answer] https://developer.apple.com/forums/thread/126435
- Which group covers which command is **[Unverified]**. Likely mapping: playpause/next/previous need `playback`, and current track and player state need `playerInfo`. Artwork may also need `library.read`. **Action:** on a GitHub Actions macOS runner, run `sdef /System/Applications/Music.app | grep -n -B3 -A3 access-group` and put exactly the groups the code uses into the entitlement.
- Proposed entitlement:
  ```xml
  <key>com.apple.security.scripting-targets</key>
  <dict>
    <key>com.apple.Music</key>
    <array>
      <string>com.apple.Music.playback</string>
      <string>com.apple.Music.playerInfo</string>
      <string>com.apple.Music.library.read</string>
    </array>
  </dict>
  ```
- Another developer reported that this entitlement alone did not work for them (no reply in the thread). Usual causes: missing `NSAppleEventsUsageDescription`, or the Hardened Runtime's Apple Events entitlement. [Unverified] https://developer.apple.com/forums/thread/129835
- **`NSAppleEventsUsageDescription`** (Info.plist) is required since macOS 10.14. Without it the consent prompt doesn't appear, and apps built with the 10.14 SDK have been reported to quit. One string covers every target app, so mention both Music and Spotify in it. [Community report] https://mjtsai.com/blog/2018/08/23/apple-events-usage-description
- If Hardened Runtime is on (it is in Xcode templates, though the Mac App Store doesn't require it), add `com.apple.security.automation.apple-events` = true. [Verified] https://developer.apple.com/documentation/xcode/configuring-the-hardened-runtime.md
- Consent is per target app. The user sees "App would like to control Music", and a refusal shows up as an Apple Event error (usually -1743). Handle a refusal with an explanation and a button that opens System Settings > Privacy & Security > Automation. Sleeve documents the same flow. [Verified for Sleeve] https://replay.software/help/sleeve/troubleshooting
- **Reading:** `currentTrack.name/artist/album`, `playerState`, `playerPosition`; artwork through `currentTrack.artworks[0].data` or `rawData`. Artwork that Music downloaded itself (rather than embedded in the file) has been reported to come back as an unresolved `SBObject` instead of `NSData`. Code must handle a missing image. [Community report] https://developer.apple.com/forums/thread/124557
- **Control:** `playpause`, `nextTrack`, `previousTrack`.
- **macOS 26 caveat:** on Tahoe, `current track` fails (-1728) for songs not in the user's library, for autoplay and for radio. ScriptingBridge track info returned nil for some users. Apple DTS called it probably "just a bug" and advised wrapping the call in try with a fallback. No confirmed fix found. [Community reports + DTS reply] https://developer.apple.com/forums/thread/798267 , https://developer.apple.com/forums/thread/801357 , https://dougscripts.com/itunes/2025/10/whats-up-with-macos-26-tahoe-and-music/
- **Distributed notification `com.apple.Music.playerInfo`:** observing it with `DistributedNotificationCenter` is allowed. Apple's sandbox limit applies only to **sending** ("If the sending application is in an App Sandbox, userInfo must be nil"). Music isn't sandboxed in that sense, so its userInfo should arrive. [Verified for the send-side rule, quoted in https://developer.apple.com/forums/thread/129437 ; receipt of the real Music notification in a sandbox is **Unverified**: one developer's sandboxed test received full userInfo from a Music-like test post but hadn't tried real Music: https://github.com/serpcompany/tomodachi-app/pull/167 ]. Use `suspensionBehavior: .deliverImmediately`, because an agent app is rarely active. Treat the payload as untrusted. [Verified] https://developer.apple.com/documentation/foundation/distributednotificationcenter.md
- **Don't launch the player by accident:** sending an Apple Event to an app that isn't running launches it. Check `NSRunningApplication` for `com.apple.Music` first. [Inferred, standard Apple Events behaviour]

**App Review risk:** low. Name the entitlement and its purpose in the review notes.

## 2. Spotify (com.spotify.client)

**Verdict: allowed with conditions. It needs one temporary-exception entitlement, which App Review may question.**

**Does Spotify declare access groups?**
- The published copy of Spotify.sdef has **no `access-group` elements**. Its commands are `playpause`, `play`, `pause`, `next track`, `previous track` and `play track`. Its properties include `current track` (with `name`, `artist`, `album`, `id`, `duration`, `artwork`), `player state` and `player position`. [Verified for that copy, which is an older sdef from a 2015 project] https://github.com/gophergala/teamOFP/blob/master/Spotify.sdef
- The current Spotify client exposes `artwork url of current track`, an https URL. [Community] https://gist.github.com/zfarbp/581ce7e50a1b5740b4d31f007cac87fb
- **[Unverified]:** whether the **current** Spotify build has added access groups. **Action:** on a macOS runner (or a real Mac), install Spotify and run `sdef /Applications/Spotify.app | grep access-group`. If any appear, switch to scripting-targets.

**So the route is the temporary exception:**
```xml
<key>com.apple.security.temporary-exception.apple-events</key>
<array>
  <string>com.spotify.client</string>
</array>
```
- The key enables "sending of Apple events to one or more destination apps". When you use a temporary exception, you must "identify the entitlement… in the App Sandbox Entitlement Usage Information section in App Store Connect and explain why your app needs the exception." [Verified] https://developer.apple.com/library/mac/documentation/Miscellaneous/Reference/EntitlementKeyReference/Chapters/AppSandboxTemporaryExceptionEntitlements.html
- QA1888: a temporary exception "is needed when an app doesn't implement the necessary access groups". It is "intended to be temporary". For third-party targets, ask the developer to add access groups. Requests for **Finder and System Events** "will likely result in rejection". Spotify is not named. [Verified] https://developer.apple.com/library/archive/qa/qa1888/_index.html
- App Store Connect's Usage Information field should say why the entitlement is needed and how reviewers can assess it, and give a bug ID if it works around a missing sandbox feature. [Verified] https://www.developer.apple.com/help/app-store-connect/reference/app-uploads/app-sandbox-information
- Apple DTS (Quinn): App Review "rarely approves folks to use temporary exception entitlements". Elsewhere (Oct 2020) DTS said App Review "takes a very dim view… especially when they do things, like script the Finder, which can result in a complete sandbox escape". [Verified, Apple staff, but DTS doesn't speak for App Review] https://origin-devforums.apple.com/forums/thread/823455 , https://developer.apple.com/forums/thread/663311
- A community answer fixed Spotify scripting from a sandboxed app with exactly `temporary-exception.apple-events` = `com.spotify.client` (plus System Events, which we must **not** add). It doesn't say whether that app went to the Mac App Store. [Community] https://developer.apple.com/forums/thread/772306

**Evidence that App Review accepts it for this use: live Mac App Store apps that control Spotify** (listings checked Oct to Dec 2026):

| App | Developer | Price | Spotify | Source |
|---|---|---|---|---|
| Sleeve | Replay Software | $7.99 | Yes (+ Apple Music, Doppler); needs Automation permission | https://apps.apple.com/us/app/sleeve/id1606145041?mt=12&uo=4 , https://replay.software/help/sleeve/troubleshooting |
| NotchNest | Satnam Singh | Free + IAP ($2.99/mo, $14.99/yr or lifetime) | Yes (+ Apple Music, YouTube Music). Developer told a reviewer that "Apple's restrictions prevent direct access to macOS Now Playing" | https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12 |
| NotchBar | DRO1D LABS | $4.99 | Yes (+ Apple Music) | https://apps.apple.com/us/app/notchbar-notch-control-center/id6757987631?mt=12 |
| NotchVinyl | BREE AI TECH | Free + IAP | Yes (Spotify is a premium feature) | https://apps.apple.com/app/id6748892933 |
| NotchBox | 裕涛 兰 | Free + $7.99 Pro | Yes (+ Apple Music) | https://apps.apple.com/au/app/id6737410946 |
| Spotica Menu | John Sproull | Free + $4.99 | Yes (+ Apple Music) | https://apps.apple.com/us/app/spotica-menu/id570549457?mt=12 |

- **[Inferred]:** new Mac App Store apps must be sandboxed (2.4.5(i)), and Spotify has no access groups, so these apps almost certainly ship the `com.spotify.client` temporary exception. **[Unverified]:** their actual entitlements. To confirm, download one free app (NotchNest) on a real Mac and run `codesign -d --entitlements - /Applications/NotchNest.app`. Apple DTS suggests this check: https://developer.apple.com/forums/thread/707680 . (A GitHub runner can't download Mac App Store apps without an Apple ID.)
- Caveat: Spotica Menu is from 2012 and could predate the sandbox requirement. The other five are recent.

**Spotify playback-state notification**
- `com.spotify.client.PlaybackStateChanged` is a distributed notification posted by the Spotify client. As in section 1, the sandbox restricts only senders, so a sandboxed observer should receive it. [Inferred; **Unverified** on a real system] https://github.com/serpcompany/tomodachi-app/pull/167
- Use it to avoid polling: refresh through Apple Events only when the notification fires. This keeps idle CPU near zero.

**Artwork**
- `artwork url of current track` returns an https URL, which the app downloads. That needs `com.apple.security.network.client` = true. [Inferred from the sandbox network rules; the property is community-documented] https://gist.github.com/zfarbp/581ce7e50a1b5740b4d31f007cac87fb
- If the app shows Spotify cover art, follow Spotify's policy where it applies (attribution and link back to Spotify). See the terms note below.

**Spotify Web API as an alternative: not viable for the MVP**
- Since 15 May 2025, extended Web API access is "reserved for apps with established, scalable, and impactful use cases". [Verified] https://developer.spotify.com/blog/2025-04-15-updating-the-criteria-for-web-api-extended-access
- 6 Feb 2026: Development Mode requires a **Spotify Premium** account. It is capped at **5 authorized users** per Client ID and **one** Development Mode Client ID per developer, with fewer endpoints. This applied to new IDs from 11 Feb 2026 and to all IDs from 9 Mar 2026. [Verified] https://developer.spotify.com/blog/2026-02-06-update-on-developer-access-and-platform-security
- The current "Access tiers" page lists two tiers. **Personal**: the owner plus up to five users, and the owner needs Premium. **Business**: "A registered business, business verification, and approval for your integration." [Verified] https://developer.spotify.com/business/documentation/web-api/concepts/access-tiers.md . TechCrunch reports the March 2025 criteria included 250,000 MAU. That is secondary and not on the current Spotify page. https://techcrunch.com/2026/02/06/spotify-changes-developer-mode-api-to-require-premium-accounts-limits-test-users/
- The playback-control endpoints "only work for users who have Spotify Premium" (scope `user-modify-playback-state`). [Verified] https://developer.spotify.com/business/documentation/web-api/reference/start-a-users-playback
- Sleeve uses the Web API only for an optional "save to Liked Songs" feature. Its connection has to be renewed about every 6 months, and playback goes through Apple Events. [Verified from the listing]

**Spotify terms and branding** (these apply to apps on the Spotify Developer Platform; local AppleScript control arguably isn't covered, but App Review 5.2.2 asks for permission to use third-party services, so follow them anyway):
- The app name must not begin with "Spot", be confusingly similar to Spotify, imply endorsement, or look like a Spotify product. [Verified] https://developer.spotify.com/business/documentation/policy.md
- Cover art and metadata should be attributed to Spotify and link back to the item on Spotify. [Verified, same source]
- Guideline 5.2.2: if the app uses a third-party service, "ensure that you are specifically permitted to do so… Authorization must be provided upon request." [Verified] https://developer.apple.com/app-store/review/guidelines/
- Guideline 4.1(c): don't use another developer's brand in the app's icon or name. "Works with Spotify" in the description is the usual pattern (as in Sleeve's listing). [Verified rule; the pattern is Inferred]

**App Review risk: medium.** Mitigations:
1. Request only `com.spotify.client`. Never System Events, Finder or Terminal.
2. Write a precise Usage Information justification: Spotify has no scripting access groups, the app only sends playpause, next, previous and reads current-track properties, and user consent goes through the Automation prompt.
3. Keep Spotify behind a feature flag. If App Review rejects the entitlement, ship Apple Music only and add Spotify later.
4. Ask Spotify (through their community or developer feedback) to add sdef access groups. QA1888 recommends this, and the bug or ticket reference strengthens the justification.

## 3. MediaRemote.framework

**Verdict: not allowed.**
- MediaRemote is a private framework (in `/System/Library/PrivateFrameworks`, with no public headers or docs). [Verified that it is undocumented] https://www.notchstar.com/glossary/mediaremote/
- Guideline 2.5.1: "Apps may only use public APIs". [Verified] https://developer.apple.com/app-store/review/guidelines/
- macOS 15.4 blocked third-party processes from MediaRemote behind an entitlement. A loophole for bundle IDs starting with `com.apple` was reported. Workarounds load a custom framework through `/usr/bin/perl` (mediaremote-adapter), which is still private API use and wouldn't survive App Review or the sandbox. [Community, BetterTouchTool developer] https://community.folivora.ai/t/now-playing-is-no-longer-working-on-macos-15-4/42802 , https://favtray.com/blog/notch-app-permissions-mac
- NotchNest, on the Mac App Store, told a reviewer that "Apple's restrictions prevent direct access to macOS Now Playing". This matches the claim that App Store apps can't use MediaRemote. [Verified quote from listing] https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12
- Consequence: an App Store build can show now-playing only for apps that are scriptable or post notifications (Music, Spotify, possibly others). That's a real gap versus boring.notch, Alcove and similar apps distributed outside the store, and should be stated plainly in the listing.

## 4. Borderless panel over the notch

**Verdict: allowed.**
- `NSWindow.CollectionBehavior` (public, macOS 10.5+) includes `canJoinAllSpaces` ("can appear in all spaces"), `fullScreenAuxiliary` ("displays on the same space as the full screen window"), `stationary` (unaffected by Mission Control) and `ignoresCycle`. [Verified] https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct.md
- Window levels (`.statusBar`, `.popUpMenu`, `.screenSaver`) are public `NSWindow.Level` constants. No sandbox entitlement governs window level. [Inferred: no sandbox or review rule found that limits it]
- `NSScreen.safeAreaInsets` (macOS 12+): "On some Macs, the insets reflect the portion of the screen covered by the camera housing." [Verified] https://developer.apple.com/documentation/appkit/nsscreen/safeareainsets.md
- `NSScreen.auxiliaryTopLeftArea` / `auxiliaryTopRightArea` (macOS 12+): the unobscured top corners. They are nil when the top isn't obscured, so the notch is the gap between them. [Verified] https://developer.apple.com/documentation/appkit/nsscreen/auxiliarytopleftarea-uglc.md
- Fallback for Macs without a notch: if `safeAreaInsets.top == 0`, draw a pill below the menu bar on the chosen screen. Hide the panel whenever an app is in full screen, or keep it as a user setting.
- **Guidelines:** no Mac guideline forbids overlays near the menu bar. The relevant rules are:
  - 5.2.5: don't create an app "confusingly similar to an existing Apple product, interface (such as Finder)…". Don't call it "Dynamic Island", which is Apple's name, and don't copy its exact animation or appearance. [Verified rule] https://developer.apple.com/app-store/review/guidelines/
  - 2.5.9: apps that "alter or disable the functions of… native user interface elements or behaviors will be rejected." The panel must never block menu bar clicks when collapsed. Keep the collapsed hit area to the notch rectangle and let other clicks pass through (`ignoresMouseEvents` outside the hot area). [Verified rule; applying it here is Inferred]
  - 2.5.8: "Apps that create alternate desktop/home screen environments will be rejected." A notch panel is not a desktop replacement. [Inferred]
- Precedent: at least five notch apps are live on the Mac App Store (NotchNest, NotchBar, NotchVinyl, NotchBox, among others; see the table in section 2). [Verified listings]
- Use `LSUIElement` = YES (agent app with no Dock icon) and offer a menu bar item for settings and quit. 2.4.5(iii) says Mac apps "should not automatically add their icons to the Dock". [Verified rule]

## 5. Hover over the notch without Accessibility

**Verdict: allowed. Use the app's own window, with no permission.**
- Recommended: a small transparent panel exactly over the notch, with an `NSTrackingArea` (`.mouseEnteredAndExited`, `.activeAlways`). Tracking areas belong to the app's own window, so no TCC permission applies. [Inferred: standard AppKit; no permission is listed for it]
- Global monitors: Apple says a global monitor "may only monitor **key** events if accessibility is enabled or if the application is trusted for accessibility". Mouse events aren't listed as needing it. [Verified] https://developer.apple.com/library/mac/documentation/cocoa/conceptual/eventoverview/MonitoringEvents/MonitoringEvents.html . Global `.mouseMoved` monitoring inside the sandbox is **[Unverified]**; test on device. It also costs CPU on every mouse move, so tracking areas are better.
- Apple DTS: for sandboxed apps, `NSEvent` global key monitors "require the Accessibility privilege", while `CGEventTap` uses Input Monitoring, which is "easily available to sandboxed apps, and even apps published on the Mac App Store". General Accessibility APIs aren't supported in sandboxed apps without temporary exceptions. [Verified, Apple staff] https://developer.apple.com/forums/thread/707680 , https://developer.apple.com/forums/thread/780626 , https://developer.apple.com/forums/thread/811443
- For the MVP: no Accessibility and no Input Monitoring. Hover and click work through the app's own window.

## 6. File shelf (drag in, drag out, persistence)

**Verdict: allowed.**
- Apple: the system extends the sandbox to URLs from open and save panels "or items dragged to your app's icon in the Dock". Security-scoped bookmarks made with `.withSecurityScope` let the app "access the resource… regardless of whether your app exits". Call `startAccessingSecurityScopedResource()` on the resolved URL, and refresh stale bookmarks. Use `.securityScopeAllowOnlyReadAccess` if the app only needs to read. [Verified] https://developer.apple.com/tutorials/data/documentation/security/accessing-files-from-the-macos-app-sandbox.md
- Drops onto the app's **window**: Apple DTS (2025) says to create a security-scoped bookmark from the dropped URL **inside the drop callback**, resolve it, and use only the resolved URL. `NSItemProvider` transformations can strip the scope. [Verified, Apple staff] https://developer.apple.com/forums/thread/802786
- Known trap: reading the file URL from the pasteboard *during* the drag (before the drop) can stop the sandbox from granting access. Check UTIs while dragging and read URLs only on drop. [Community] https://mjtsai.com/blog/2024/01/10/mac-app-sandboxing-interferes-with-drag-drop/
- Entitlements:
  - `com.apple.security.files.user-selected.read-write` (or `read-only`) [Verified, same Apple article]
  - `com.apple.security.files.bookmarks.app-scope`: named in the request. Apple's current article doesn't list the key by name. It is the legacy key for app-scoped bookmarks and is still listed in Apple's entitlement reference. Whether current SDKs need it explicitly is **[Unverified]**; include it, since it's harmless.
- Alternative or fallback: copy dropped files into the container (`Application Support/<bundle>/Shelf`). This is simpler and survives renames, but it duplicates large files and becomes a separate copy. Decision for the MVP: store bookmarks (references). For files that later fail to resolve, show a "missing" state. NotchBar's listing says it "stores references rather than copies", which suggests App Review accepts that model. [Verified listing]
- Drag out: provide `NSItemProvider` / `NSPasteboardItem` with the file URL of a resolved bookmark (with access started) or of a container copy. **[Unverified]** that drag-out works for bookmarked files outside the container. Test on a runner (UI test) and on a real Mac.

## 7. Launch at login

**Verdict: allowed with conditions.**
- `SMAppService.mainApp` (macOS 13+): "Use this SMAppService to configure the main app to launch at login." [Verified] https://developer.apple.com/documentation/servicemanagement/smappservice/mainapp.md
- `register()` "registers the service so it can begin launching subject to user approval". It returns `kSMErrorLaunchDeniedByUser` if the user hasn't approved. Check `status` (`.enabled`, `.requiresApproval`) and link to System Settings > General > Login Items. [Verified] https://developer.apple.com/documentation/servicemanagement/smappservice/register().md
- 2.4.5(iii): Mac apps "may not auto-launch or have other code run automatically at startup or login without consent". [Verified] https://developer.apple.com/app-store/review/guidelines/
- Implementation: a toggle in Settings, **off by default**, that calls register or unregister only when the user flips it. An onboarding screen may offer the toggle but must not pre-tick it.

## 8. Other 2.4.5 / 2.5 / 4.x / 5.x traps for a notch utility

All quoted from https://developer.apple.com/app-store/review/guidelines/ [Verified]:
- **2.4.5(i)** must be sandboxed. **(ii)** single bundle with no installers. **(iii)** no login launch without consent and no Dock icon added automatically. **(iv)** no downloading code. **(v)** no root. **(vi)** no license screens or keys. **(vii)** updates only through the Mac App Store, so no Sparkle in the App Store build. **(viii)** run on the current OS and no deprecated tech.
- **2.5.1** public APIs only, used for their intended purpose. This rules out MediaRemote, private CGS/SkyLight window APIs, private display brightness APIs and DisplayServices.
- **2.5.2** no reading or writing outside the container except through approved mechanisms.
- **2.5.9** don't alter or disable native UI elements or behaviours. **Volume and brightness HUD replacement** (as in boring.notch) needs Accessibility or event taps to swallow media keys, plus private APIs to hide the system HUD. Leave it out of the App Store build. [Inferred from the rule + DTS statements in section 5]
- **2.5.14** explicit consent and a visible indicator for any camera or mic use. A "mirror" (camera) feature would need the camera entitlement, `NSCameraUsageDescription`, and the green light. It's not in the MVP.
- **4.1(a)/(c)** copycats: don't copy NotchNook, Alcove or boring.notch names, icons or UI, and don't use Spotify or Apple marks in the icon or name.
- **4.2** minimum functionality: "If your app is not particularly useful, unique, or 'app-like'…". A notch app with only a music widget risks this. The shelf plus the differentiator helps.
- **4.2.3(i)** "should work on its own without requiring installation of another app". The app must be useful without Spotify (shelf, Apple Music, differentiator) and say so clearly when no player is installed. [Inferred]
- **5.2.2** third-party service permission (Spotify, section 2). **5.2.5** don't look confusingly like Apple products or interfaces.
- **Menu bar extras:** no guideline restricts them. Use `NSStatusItem` or the SwiftUI `MenuBarExtra` for settings and quit, so an agent app always has a visible way to quit. [Inferred]
- **Temporary-exception justification** goes in App Store Connect > App Sandbox Information. [Verified] https://www.developer.apple.com/help/app-store-connect/reference/app-uploads/app-sandbox-information

## Proposed entitlements and Info.plist (MVP)

```xml
<!-- Entitlements -->
<key>com.apple.security.app-sandbox</key><true/>
<key>com.apple.security.network.client</key><true/>            <!-- Spotify artwork URL -->
<key>com.apple.security.files.user-selected.read-write</key><true/>
<key>com.apple.security.files.bookmarks.app-scope</key><true/>
<key>com.apple.security.automation.apple-events</key><true/>   <!-- only if Hardened Runtime is on -->
<key>com.apple.security.scripting-targets</key>
<dict>
  <key>com.apple.Music</key>
  <array>
    <string>com.apple.Music.playback</string>
    <string>com.apple.Music.playerInfo</string>
    <string>com.apple.Music.library.read</string>  <!-- confirm against sdef -->
  </array>
</dict>
<key>com.apple.security.temporary-exception.apple-events</key>
<array><string>com.spotify.client</string></array>             <!-- justify in App Store Connect -->

<!-- Info.plist -->
<key>LSUIElement</key><true/>
<key>NSAppleEventsUsageDescription</key>
<string>Shows the song playing in Music or Spotify and lets you play, pause and skip from the notch.</string>
```

## What only a real MacBook (or a signed build) can confirm

1. The Automation consent prompt appears and refusal is handled, for Music and for Spotify. Runners have no interactive TCC.
2. The exact Music access groups each command needs (the sdef dump runs on a runner; behaviour needs a signed sandboxed build plus consent).
3. The real `com.apple.Music.playerInfo` and `com.spotify.client.PlaybackStateChanged` notifications arrive in the sandboxed app with userInfo.
4. Notch geometry from `auxiliaryTop*Area` on 14"/16" MacBooks, the fallback on external displays, and full-screen behaviour.
5. Drag-out of bookmarked files after relaunch.
6. Whether App Review accepts the Spotify temporary exception (only a submission can confirm it, and submission needs the owner's approval).
7. Competitors' entitlements (`codesign -d --entitlements -`), to confirm the Spotify precedent.

## Sources (all URLs cited above)
- App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- QA1888 Sandboxing and Automation: https://developer.apple.com/library/archive/qa/qa1888/_index.html
- Temporary exception entitlements: https://developer.apple.com/library/mac/documentation/Miscellaneous/Reference/EntitlementKeyReference/Chapters/AppSandboxTemporaryExceptionEntitlements.html
- App Store Connect, App Sandbox Information: https://www.developer.apple.com/help/app-store-connect/reference/app-uploads/app-sandbox-information
- Hardened runtime: https://developer.apple.com/documentation/xcode/configuring-the-hardened-runtime.md
- Accessing files from the sandbox: https://developer.apple.com/tutorials/data/documentation/security/accessing-files-from-the-macos-app-sandbox.md
- SMAppService.mainApp / register(): https://developer.apple.com/documentation/servicemanagement/smappservice/mainapp.md , https://developer.apple.com/documentation/servicemanagement/smappservice/register().md
- NSScreen safeAreaInsets / auxiliaryTopLeftArea: https://developer.apple.com/documentation/appkit/nsscreen/safeareainsets.md , https://developer.apple.com/documentation/appkit/nsscreen/auxiliarytopleftarea-uglc.md
- NSWindow.CollectionBehavior: https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct.md
- Monitoring Events: https://developer.apple.com/library/mac/documentation/cocoa/conceptual/eventoverview/MonitoringEvents/MonitoringEvents.html
- DistributedNotificationCenter: https://developer.apple.com/documentation/foundation/distributednotificationcenter.md
- Forums: 126435, 129835, 129437, 124557, 798267, 801357, 663311, 823455, 772306, 707680, 780626, 811443, 802786 (developer.apple.com/forums/thread/<id>)
- Spotify: https://developer.spotify.com/blog/2025-04-15-updating-the-criteria-for-web-api-extended-access , https://developer.spotify.com/blog/2026-02-06-update-on-developer-access-and-platform-security , https://developer.spotify.com/business/documentation/web-api/concepts/access-tiers.md , https://developer.spotify.com/business/documentation/web-api/reference/start-a-users-playback , https://developer.spotify.com/business/documentation/policy.md
- Spotify sdef copy: https://github.com/gophergala/teamOFP/blob/master/Spotify.sdef ; artwork url: https://gist.github.com/zfarbp/581ce7e50a1b5740b4d31f007cac87fb
- MediaRemote 15.4: https://community.folivora.ai/t/now-playing-is-no-longer-working-on-macos-15-4/42802 , https://www.notchstar.com/glossary/mediaremote/ , https://favtray.com/blog/notch-app-permissions-mac
- App Store listings: Sleeve https://apps.apple.com/us/app/sleeve/id1606145041?mt=12&uo=4 ; NotchNest https://apps.apple.com/us/app/notchnest-dynamic-notch-bar/id6747612321?mt=12 ; NotchBar https://apps.apple.com/us/app/notchbar-notch-control-center/id6757987631?mt=12 ; NotchVinyl https://apps.apple.com/app/id6748892933 ; NotchBox https://apps.apple.com/au/app/id6737410946 ; Spotica Menu https://apps.apple.com/us/app/spotica-menu/id570549457?mt=12
- Other: https://mjtsai.com/blog/2018/08/23/apple-events-usage-description , https://mjtsai.com/blog/2024/01/10/mac-app-sandboxing-interferes-with-drag-drop/ , https://dougscripts.com/itunes/2025/10/whats-up-with-macos-26-tahoe-and-music/ , https://replay.software/help/sleeve/troubleshooting , https://github.com/serpcompany/tomodachi-app/pull/167 , https://techcrunch.com/2026/02/06/spotify-changes-developer-mode-api-to-require-premium-accounts-limits-test-users/
