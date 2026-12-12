# Test report (12 Dec 2026)

Final CI run: run 7, commit fca34ea, GitHub `macos-15` runner (macOS 15.8.3, virtual Apple M2 Pro, one 1024 x 768 display, no notch), Xcode 26.3. Screenshots and raw logs for every run are on the `screenshots` branch under `runs/<run>-<commit>/`.

## What passed on CI

| Check | Result |
|---|---|
| Core logic unit tests (geometry, display policy, hover intent, shelf, settings, now-playing parsing, full-screen detection) | 48 of 48 pass |
| App unit tests (shelf bookmarks incl. moved and deleted files, drag-out provider, settings) | 10 of 10 pass |
| UI tests | 8 of 8 pass |
| Idle CPU, 60 s, normal mode | 0.000% (no CPU time used) |
| Idle memory | 32.4 MB, flat |
| Stress: 300 panel open/close, 30 shelf fills | finished, memory 38.3 → 38.7 MB |
| `leaks` after stress | 0 leaks |
| Address Sanitizer stress run | 0 reports |
| Thread Sanitizer stress run + core tests | 0 reports, pass |
| Release build entitlements | sandbox, user-selected files, bookmarks, network client, Apple Events (Music groups + Spotify exception); no debug entitlement |
| Private framework symbols in Release binary | none found |

## UI tests and what they really cover

| Test | Covers | Limits |
|---|---|---|
| Collapsed panel on screen | panel exists at the top centre with a simulated notch | simulated notch, not real hardware |
| Expanded panel, media controls | layout, buttons change state | uses demo media data; no real Music or Spotify |
| Shelf shows seeded files and clears | shelf list, count, clear | files added in code, not by Finder drag |
| Settings window | defaults, switches change | |
| Launch at login gives feedback | switch reacts and shows a message | login item not proven to launch at login |
| Panel hides in full screen and returns | own full-screen window: panel leaves, then is drawn again after exit | own app's window, not Safari/video; non-notched display |
| Panel stays in full screen when setting is off | setting respected | same |
| Permission prompt when Automation denied | guidance and System Settings button appear | denial simulated; real prompt never shown on CI |

## Review passes

- **Pass 1** (crashes, memory, idle CPU, sanitizers): nothing found.
- **Pass 2** (code review of permission denial, displays, full screen, sleep and file edge cases): no crashes or serious issues. Two smaller fixes made and retested: shelf items now follow files that were moved or renamed, and panels rebuild after the Mac wakes from sleep.

Earlier fixes found by the test loop: the Settings window didn't fit small screens; the no-notch bar covered menu bar items (now a thin bar); the full-screen setting did nothing on its own (full-screen detection added); the permission prompt's button wasn't reachable by accessibility tools; Release builds carried a debug entitlement.

## Not tested (needs a real Mac)

Everything in [real-mac-checklist.md](real-mac-checklist.md), most importantly: real notch alignment and hover, real Music and Spotify control and the Automation prompt, Finder drag in and out, launch at login, external displays and pointer mode, other apps' full screen (especially the notched "below camera" case), sleep and wake, macOS 26. None of these are reported as passing.
