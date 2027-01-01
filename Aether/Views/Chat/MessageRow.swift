import SwiftUI
import UIKit

/// One chat bubble, plus any cards and Aether's "How I got this" steps.
struct MessageRow: View {
    let message: ChatMessage
    @EnvironmentObject var core: AetherCore
    @State private var showThoughts = false

    private var isUser: Bool { message.speaker == .user }
    /// Aether's words without any model thinking tags (older saved chats could still have them).
    private var shownText: String { isUser ? message.text : TextKit.stripModelTags(message.text) }
    private var hasContent: Bool { !shownText.isEmpty || !message.cards.isEmpty || message.imageFile != nil }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if isUser { Spacer(minLength: 60) }
            if !isUser {
                OrbStill(mood: .idle, look: .zero)
                    .frame(width: 26, height: 26)
                    .padding(.top, 4)
            }
            VStack(alignment: isUser ? .trailing : .leading, spacing: 8) {
                if let file = message.imageFile, let image = UIImage(contentsOfFile: Persistence.imageURL(file).path) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 260, maxHeight: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                if !shownText.isEmpty {
                    Text(shownText)
                        .textSelection(.enabled)
                        .foregroundStyle(isUser ? Color.black : AetherTheme.fg)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(bubble)
                        .contextMenu {
                            Button { UIPasteboard.general.string = shownText } label: { Label("Copy", systemImage: "doc.on.doc") }
                            if !isUser {
                                Button { core.speak(shownText, cards: message.cards) } label: { Label("Read aloud", systemImage: "speaker.wave.2") }
                            }
                        }
                }
                ForEach(Array(message.cards.enumerated()), id: \.offset) { _, card in
                    CardView(card: card, messageID: message.id)
                        .frame(maxWidth: 560, alignment: .leading)
                }
                // "How I got this" only ever sits under its own message.
                if !message.thoughts.isEmpty, hasContent {
                    thoughtsView
                }
            }
            if !isUser { Spacer(minLength: 40) }
        }
    }

    @ViewBuilder
    private var bubble: some View {
        if isUser {
            RoundedRectangle(cornerRadius: 18, style: .continuous).fill(AetherTheme.ace)
        } else {
            RoundedRectangle(cornerRadius: 18, style: .continuous).fill(AetherTheme.card)
        }
    }

    private var thoughtsView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                withAnimation(AetherMotion.now(.bouncy)) { showThoughts.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "brain")
                        .symbolEffect(.bounce, value: showThoughts)
                    Text("How I got this")
                    if let s = message.source { Text("· \(s)").foregroundStyle(AetherTheme.muted.opacity(0.7)) }
                    // The chevron spins round to point the other way.
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(showThoughts ? 180 : 0))
                }
                .font(.caption)
                .foregroundStyle(AetherTheme.muted)
                .contentShape(Rectangle())
            }
            .buttonStyle(BouncyButtonStyle(depth: 0.95))
            if showThoughts {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(message.thoughts.enumerated()), id: \.offset) { i, t in
                        Text("\(i + 1). \(t)")
                            .font(.caption)
                            .foregroundStyle(AetherTheme.muted)
                    }
                }
                .padding(.leading, 4)
                .transition(.scale(scale: 0.9, anchor: .topLeading).combined(with: .opacity))
            }
        }
    }
}
