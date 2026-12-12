# App Store listing (draft)

Working name: **Lintel**. An exact "Lintel" was not found in an App Store search on 12 Dec 2026 (a different app, "LintelHub", exists). The only real check is reserving the name in App Store Connect, plus a trademark search before launch. Backup names: Notch Lintel, Lintel for Notch, Quiet Notch.

Limits are Apple's character limits for each field.

## Name (30)
Lintel

## Subtitle (30)
Music & files in your notch
(27 characters. Alternative: "A notch that stays out of the way", 33, too long.)

## Promotional text (170, can change without review)
Music controls and a file shelf in your MacBook's notch that hide in full screen, follow the display you choose and never open by accident. One price, no subscription.

## Description (4000)
Lintel turns the notch on your MacBook into a small, calm panel for the two things you reach for most: what's playing and the files you're moving around.

Most notch apps get in the way. Lintel is built to stay out of it.

STAYS OUT OF YOUR WAY
• Hides on any display showing a full-screen app or video, and comes back when you leave it.
• Choose where it appears: the built-in display only, every display, or just the display your pointer is on.
• A short hover delay means it opens when you mean it to. Prefer clicking? Switch to click to open.
• Works on Macs and monitors without a notch, as a thin bar at the top centre.

MUSIC
• See the artwork, song and artist from Apple Music or Spotify.
• Play, pause and skip without leaving what you're doing.
• Updates the moment the song changes. Lintel never launches your music app on its own.

FILE SHELF
• Drag files onto the notch to hold them for later.
• Drag them out into any app or folder when you need them.
• Open, show in Finder or remove from the shelf with a right-click.

LIGHT AND PRIVATE
• Uses no CPU while idle: no timers, no polling.
• No Accessibility permission, no screen recording, no private system APIs.
• Collects no data. No account, no tracking, no analytics.

Lintel asks for permission to control Music or Spotify the first time it talks to them. You can turn either player off in Settings.

One purchase. No subscription.

## Keywords (100, comma separated, no spaces needed)
notch,dynamic,island,music,spotify,shelf,drag,drop,menu bar,now playing,macbook,widget,controls
(95 characters. Don't repeat words already in the name or subtitle; Apple indexes those. Don't use competitor names.)

## Category
Primary: Utilities. Secondary: Productivity.

## Price
$4.99 one-time (Tier equivalent in other storefronts). No in-app purchases.

## Age rating
4+ (no objectionable content; answer "None" to every questionnaire item).

## Privacy label (App Privacy in App Store Connect)
Data Not Collected. See privacy-policy.md.

## Support and marketing URLs
Needed before submission: a support page and the privacy policy page, both public. The landing page in landing-page.md can host both.

## Screenshots (Mac: 16:10, one of 1280x800, 1440x900, 2560x1600, 2880x1800)
1. Expanded panel with artwork playing, on a notched MacBook desktop. Caption: "Your music, in the notch."
2. File shelf with three files, one being dragged out. Caption: "Park files. Drag them out later."
3. Full-screen video with no panel, small inset of Settings switch. Caption: "Gone in full screen."
4. Settings "Stay out of the way" section. Caption: "You choose where and how it opens."
5. Two displays, panel on the one with the pointer. Caption: "Follows the display you're using."
The CI screenshots are from a 1024x768 virtual display with no wallpaper, so they are not usable for the store. Final shots need a real MacBook.

## App Review notes (paste into "Notes" in App Store Connect)
Lintel is a menu bar app (LSUIElement). Its panel sits over the camera housing at the top centre of the screen; click or hover there to open it. The menu bar icon also has "Open Panel" and "Settings…".

Apple Events: Lintel sends Apple Events only to Music (scripting-targets entitlement, access groups com.apple.Music.playback and com.apple.Music.library.read) and to Spotify (temporary exception for com.spotify.client), to read the current track and to play, pause and skip. It only does this while that player is already running and never launches it. Spotify has no scripting access groups, which is why the temporary exception is needed. Spotify support can be switched off in Settings.

Network: used only to download Spotify's album artwork from the URL Spotify itself provides.

Files: only files the user drags onto the shelf, stored as security-scoped bookmarks.

No account or sign-in is needed to review the app.
