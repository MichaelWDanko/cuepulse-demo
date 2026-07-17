import CuePulse

extension Cue {
    var title: String { rawValue.capitalized }

    var character: String {
        switch self {
        case .chime: "Soft ascending bell"
        case .sparkle: "Quick four-note twinkle"
        case .droplet: "Smooth downward glide"
        case .bloom: "Warm, slow swell"
        case .whisper: "Breathy quiet texture"
        case .tick: "Crisp instant tick"
        case .press: "Dull muted knock"
        case .release: "Bright springy tick"
        case .toggle: "Mechanical click-clack"
        case .success: "Warm confirmation"
        case .error: "Calm descending refusal"
        case .page: "Papery flick and glass tick"
        case .loading: "Unresolved rising shimmer"
        case .ready: "Focus tick and harmonic bloom"
        }
    }

    var symbol: String {
        switch self {
        case .chime: "bell.fill"
        case .sparkle: "sparkles"
        case .droplet: "drop.fill"
        case .bloom: "leaf.fill"
        case .whisper: "wind"
        case .tick: "cursorarrow.click"
        case .press: "hand.tap.fill"
        case .release: "arrow.up.circle.fill"
        case .toggle: "switch.2"
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        case .page: "book.pages.fill"
        case .loading: "hourglass"
        case .ready: "bolt.fill"
        }
    }
}
