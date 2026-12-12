# Phase 1 research summary (12 Dec 2026)

Full write-ups with a source link on every claim:
[competitors.md](competitors.md) · [complaints.md](complaints.md) · [app-store-rules.md](app-store-rules.md)

## Verdict on the market

It is crowded. About 35 notch apps exist. The best-known (NotchNook, Alcove, DynamicLake, boring.notch, Atoll) sell or ship outside the Mac App Store, and several rely on private APIs that macOS keeps breaking. The App Store side has many small sandboxed apps (NotchNest, NotchBox, NotchThings, Perch, NotchBuddy, NotchDrop, ILoveNotch) that already ship Apple Music, Spotify and a file shelf, none with visible traction. A generic "dynamic island for Mac" would not stand out. Winning needs one thing done visibly better.

## Gaps ranked by evidence

| Rank | Gap | Distinct sources |
|---|---|---|
| 1 | Media controls that keep working after macOS updates and pick the right player | 16 |
| 2 | Correct behaviour in full screen and on multiple / external displays | 28 |
| 3 | Low idle CPU, battery, memory, disk | 17 |
| 4 | Calm hover and animation (no false opens, click-to-open option) | 15+ |
| 5 | Stability after sleep and OS updates | 11 |

Gap 1 is mostly caused by private APIs (MediaRemote). A sandboxed app avoids that by design but can only support Apple Music and Spotify.

## Differentiator: "stays out of your way"

One feature, built around gap 2 (the most widely reported), with gaps 3 to 5 as engineering requirements:

- **Full-screen aware:** the panel hides on any display showing a full-screen app or video, and comes back when you leave it.
- **Per-display control:** show on the built-in display only, on all displays, or only on the display with the pointer. Macs and monitors without a notch get a small pill at the top centre.
- **Hover intent:** a short delay (default 150 ms) before opening on hover, plus a click-only mode, so it never opens by accident.
- Requirements, not features: no polling timers while idle, event-driven media updates, no private APIs, no Accessibility permission.

## Price

**$4.99 one-time, paid upfront on the Mac App Store.** Sandboxed peers sell lifetime unlocks for $1.99 to $14.99; the market leaders outside the store charge $13 to $19. A low one-time price fits the "no subscription" complaints (gap 11 in complaints.md).

## App Store rules check

| Feature | Verdict |
|---|---|
| Apple Music control and now-playing | Allowed: Apple Events with `scripting-targets` entitlement, group `com.apple.Music.playback` (confirmed with `sdef` on the CI runner) |
| Spotify control | Allowed with conditions: needs the `temporary-exception.apple-events` entitlement for `com.spotify.client`. Medium review risk. At least six live App Store apps control Spotify. Kept behind a setting so it can be dropped without blocking release. |
| System-wide Now Playing (MediaRemote) | Not allowed (private API). Not used. |
| Panel over the notch | Allowed (borderless NSPanel, public NSScreen notch APIs) |
| Hover without Accessibility | Allowed (tracking area on own window) |
| File shelf drag in and out | Allowed (security-scoped bookmarks) |
| Launch at login | Allowed via `SMAppService`, off by default, user switches it on |
| Volume/brightness HUD replacement | Left out: needs Accessibility or private APIs |

## Licences

No competitor code is reused. boring.notch and Atoll are GPL-3.0 and must not be copied into a closed-source app. NotchDrop and ILoveNotch are MIT, but nothing is taken from them either.
