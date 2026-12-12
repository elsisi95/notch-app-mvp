# Tests that need a real Mac

CI runs on a virtual Mac with one 1024 x 768 display, no notch, no music apps signed in, and no way to answer permission prompts. Everything below is **untested** until someone runs it on real hardware. Tick each one on a notched MacBook running the TestFlight build.

## Notch and panel
- [ ] Collapsed panel lines up with the real camera housing (no gap, no overlap) on 14" and 16" MacBook Pro / Air.
- [ ] Hover opens after the delay; moving the pointer across the menu bar quickly does not open it.
- [ ] Click-to-open mode: hover does nothing, click toggles.
- [ ] Clicking elsewhere closes it; it never steals focus from the app you're typing in.
- [ ] Mac without a notch (or external monitor): thin bar at top centre; it doesn't cover menu bar items you use.

## Full screen
- [ ] Safari or YouTube video full screen: panel disappears on that display, comes back on exit.
- [ ] A full-screen app on the notched display with the default "below camera" layout (the hardest case for detection).
- [ ] Keynote presenting, a game, QuickTime full screen.
- [ ] A maximised (zoomed, not full-screen) window does NOT hide the panel.
- [ ] Setting off: panel stays over full-screen apps.

## Displays
- [ ] External monitor plugged in and out while running; panel moves or appears as the setting says.
- [ ] All displays / built-in only / pointer display modes; lid closed with an external monitor.
- [ ] Full screen on one display hides only that display's panel.

## Music
- [ ] First Apple Events prompt for Music appears; Allow → artwork, title, controls work.
- [ ] Don't Allow → the panel shows the "Allow access" guidance and the button opens System Settings > Automation.
- [ ] Same for Spotify (desktop app), including artwork download.
- [ ] Both players open: the one playing is shown. Neither open: neither is launched by Lintel.
- [ ] Song change updates within a second, without opening the panel.

## Shelf
- [ ] Drag a file from Finder onto the collapsed notch: panel opens, file is added.
- [ ] Drag a shelf item into Finder, Mail and Slack: the file arrives.
- [ ] Quit and relaunch: shelf items are still there and still open (bookmarks resolve).
- [ ] Move or delete a shelved file: Lintel handles it without crashing.

## System
- [ ] Open at login: switch on, log out and in, Lintel starts. Switch off, it doesn't.
- [ ] Sleep overnight, wake: panel still in place and working.
- [ ] Activity Monitor: ~0% CPU and stable memory after an hour idle with music paused, and while music plays.
- [ ] macOS 14, 15 and 26 if possible.

## Getting a build onto your Mac without Xcode
Each green CI run uploads `Lintel-test-build` (a zipped, unsigned Release build) on its run page under Actions. Unzip it and move Lintel to Applications. Because it isn't signed with your developer certificate yet, macOS blocks the first open: go to System Settings > Privacy & Security and choose Open Anyway. Signed TestFlight builds replace this once the developer account exists.
