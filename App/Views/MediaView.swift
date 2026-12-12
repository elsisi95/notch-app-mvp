import AppKit
import SwiftUI
import NotchCore

struct MediaView: View {
    @ObservedObject var media: MediaController

    var body: some View {
        Group {
            if let blocked = media.blockedPlayer {
                permissionPrompt(for: blocked)
            } else if let now = media.nowPlaying {
                player(now)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Label("Nothing playing", systemImage: "music.note")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Play something in Music or Spotify.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .accessibilityIdentifier("media-empty")
            }
        }
        .onAppear { media.panelDidAppear() }
    }

    private func player(_ now: NowPlaying) -> some View {
        HStack(spacing: 12) {
            artwork
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(now.title.isEmpty ? "Unknown title" : now.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .accessibilityIdentifier("media-title")
                Text(now.artist)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
                    .accessibilityIdentifier("media-artist")
                HStack(spacing: 14) {
                    controlButton("backward.fill", label: "Previous track", id: "media-previous") { media.send(.previousTrack) }
                    controlButton(now.state == .playing ? "pause.fill" : "play.fill",
                                  label: now.state == .playing ? "Pause" : "Play",
                                  id: "media-playpause") { media.send(.playPause) }
                    controlButton("forward.fill", label: "Next track", id: "media-next") { media.send(.nextTrack) }
                }
                .padding(.top, 4)
                Text(now.player.displayName)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.4))
                    .accessibilityIdentifier("media-source")
            }
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var artwork: some View {
        if let image = media.artwork {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .accessibilityIdentifier("media-artwork")
        } else {
            ZStack {
                Color.white.opacity(0.12)
                Image(systemName: "music.note")
                    .font(.system(size: 22))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .accessibilityIdentifier("media-artwork-placeholder")
        }
    }

    private func controlButton(_ symbol: String, label: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }

    private func permissionPrompt(for player: PlayerKind) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Allow access to \(player.displayName)", systemImage: "lock")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
            Text("Turn on \(player.displayName) for Lintel in Privacy & Security > Automation.")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
            Button("Open System Settings") { media.openAutomationSettings() }
                .controlSize(.small)
                .accessibilityIdentifier("media-open-automation")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("media-permission")
    }
}
