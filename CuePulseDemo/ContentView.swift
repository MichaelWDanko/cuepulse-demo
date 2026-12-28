import CuePulse
import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var hapticsEnabled = true
    @State private var activeCue: Cue?
    @State private var isPlayingAll = false
    @State private var selectedCue: Cue = .success

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12),
              count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.12), Color.purple.opacity(0.10), Color(.systemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    hapticsToggle
                    playAllButton

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Cue.allCases, id: \.self) { cue in
                            CueCard(cue: cue, isActive: activeCue == cue) {
                                play(cue)
                            }
                        }
                    }

                    SwiftExamples(cue: selectedCue)

                    about

                    Text("Haptics require a supported physical iPhone. The simulator safely plays sound only.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 24)
            }
            .accessibilityIdentifier("cue-palette")
        }
        .task(id: isPlayingAll) {
            if isPlayingAll { await playAll() }
        }
        .onChange(of: scenePhase) { phase in
            if phase != .active { isPlayingAll = false }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image("CuePulseMark")
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: .purple.opacity(0.25), radius: 16, y: 8)

            VStack(spacing: 4) {
                Text("CuePulse")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                Text("Small sounds. Clear interactions.")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("CuePulse. Small sounds. Clear interactions.")
    }

    private var hapticsToggle: some View {
        Toggle(isOn: $hapticsEnabled) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Haptics")
                    .font(.headline)
                Text("Add the matching tactile pattern")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .tint(.indigo)
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var playAllButton: some View {
        Button {
            isPlayingAll = true
        } label: {
            Label(isPlayingAll ? "Playing…" : "Play all cues", systemImage: "play.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(.indigo)
        .disabled(isPlayingAll)
        .accessibilityIdentifier("play-all-cues")
    }

    private func play(_ cue: Cue) {
        selectedCue = cue
        activeCue = cue
        trigger(cue)

        Task {
            try? await Task.sleep(for: .milliseconds(350))
            if activeCue == cue { activeCue = nil }
        }
    }

    @MainActor
    private func playAll() async {
        defer {
            isPlayingAll = false
            activeCue = nil
        }

        for cue in Cue.allCases {
            guard !Task.isCancelled, scenePhase == .active else { return }
            activeCue = cue
            trigger(cue)
            do {
                try await Task.sleep(for: .milliseconds(500))
            } catch {
                return
            }
        }
    }

    private func trigger(_ cue: Cue) {
        CuePulse.play(cue, haptic: hapticsEnabled)
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About CuePulse")
                .font(.title2.bold())
            Text("A native Swift sound and haptic palette for prototyping clear interaction feedback.")
                .foregroundStyle(.secondary)
            HStack(spacing: 18) {
                Link("Package", destination: URL(string: "https://github.com/MichaelWDanko/cuepulse")!)
                Link("Website", destination: URL(string: "https://cuepulse.michaelwdanko.com")!)
                Link("Privacy", destination: URL(string: "https://cuepulse.michaelwdanko.com/privacy.html")!)
            }
            .font(.subheadline.weight(.semibold))
            Text("Based on the original Cuelume sound palette by Daniel Belyi. CuePulse and Cuelume are available under the MIT License.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct SwiftExamples: View {
    let cue: Cue

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Swift examples")
                    .font(.title2.bold())
                Text("Tap a cue above to update these examples.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            CodeExample(title: "Sound only", code: "CuePulse.play(.\(cue.rawValue))")
            CodeExample(title: "Haptic only", code: "CuePulse.haptic(.\(cue.rawValue))")
            CodeExample(title: "Sound + haptic", code: "CuePulse.play(.\(cue.rawValue), haptic: true)")

            Text("Add `import CuePulse` at the top of your Swift file.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityIdentifier("swift-examples")
    }
}

private struct CodeExample: View {
    let title: String
    let code: String
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Button {
                    UIPasteboard.general.string = "import CuePulse\n\n\(code)"
                    copied = true
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        copied = false
                    }
                } label: {
                    Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderless)
            }
            Text(code)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        }
    }
}

private struct CueCard: View {
    let cue: Cue
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: cue.symbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isActive ? .white : .indigo)
                        .frame(width: 42, height: 42)
                        .background(isActive ? Color.indigo : Color.indigo.opacity(0.12), in: Circle())

                    Spacer()

                    Image(systemName: "play.circle.fill")
                        .foregroundStyle(isActive ? Color.indigo : Color.secondary.opacity(0.45))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(cue.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(cue.character)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .padding(14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isActive ? Color.indigo : Color.primary.opacity(0.08), lineWidth: isActive ? 2 : 1)
            }
            .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play \(cue.title) cue")
        .accessibilityIdentifier("cue-\(cue.rawValue)")
    }
}
