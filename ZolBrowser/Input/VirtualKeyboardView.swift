import SwiftUI

struct VirtualKeyboardView: View {
    var onKey: (_ key: String, _ code: String, _ keyCode: Int, _ down: Bool) -> Void
    var onDismiss: () -> Void

    @EnvironmentObject var settings: AppSettings

    private let rows: [[KeyDef]] = [
        [
            .init("1", "Digit1", 49), .init("2", "Digit2", 50), .init("3", "Digit3", 51),
            .init("4", "Digit4", 52), .init("5", "Digit5", 53), .init("6", "Digit6", 54),
            .init("7", "Digit7", 55), .init("8", "Digit8", 56), .init("9", "Digit9", 57),
            .init("0", "Digit0", 48)
        ],
        [
            .init("Q", "KeyQ", 81), .init("W", "KeyW", 87), .init("E", "KeyE", 69),
            .init("R", "KeyR", 82), .init("T", "KeyT", 84), .init("Y", "KeyY", 89),
            .init("U", "KeyU", 85), .init("I", "KeyI", 73), .init("O", "KeyO", 79),
            .init("P", "KeyP", 80)
        ],
        [
            .init("A", "KeyA", 65), .init("S", "KeyS", 83), .init("D", "KeyD", 68),
            .init("F", "KeyF", 70), .init("G", "KeyG", 71), .init("H", "KeyH", 72),
            .init("J", "KeyJ", 74), .init("K", "KeyK", 75), .init("L", "KeyL", 76)
        ],
        [
            .init("Z", "KeyZ", 90), .init("X", "KeyX", 88), .init("C", "KeyC", 67),
            .init("V", "KeyV", 86), .init("B", "KeyB", 66), .init("N", "KeyN", 78),
            .init("M", "KeyM", 77)
        ],
        [
            .init("Esc", "Escape", 27, width: 1.4),
            .init("Tab", "Tab", 9, width: 1.2),
            .init("Space", "Space", 32, width: 3.5),
            .init("Enter", "Enter", 13, width: 1.6),
            .init("⌫", "Backspace", 8, width: 1.3)
        ],
        [
            .init("↑", "ArrowUp", 38),
            .init("↓", "ArrowDown", 40),
            .init("←", "ArrowLeft", 37),
            .init("→", "ArrowRight", 39),
            .init("Shift", "ShiftLeft", 16, width: 1.5)
        ]
    ]

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Virtual Keyboard")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 8)

            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 5) {
                    ForEach(row) { key in
                        KeyButton(def: key) { down in
                            if settings.hapticFeedback && down {
                                let gen = UIImpactFeedbackGenerator(style: .light)
                                gen.impactOccurred()
                            }
                            onKey(key.key, key.code, key.keyCode, down)
                        }
                    }
                }
            }
        }
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 6)
        .padding(.bottom, 4)
    }
}

private struct KeyDef: Identifiable {
    let id = UUID()
    let key: String
    let code: String
    let keyCode: Int
    var width: CGFloat = 1.0

    init(_ key: String, _ code: String, _ keyCode: Int, width: CGFloat = 1.0) {
        self.key = key
        self.code = code
        self.keyCode = keyCode
        self.width = width
    }
}

private struct KeyButton: View {
    let def: KeyDef
    let onPress: (Bool) -> Void

    @State private var pressed = false

    var body: some View {
        Text(def.key)
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(pressed ? Color.accentColor.opacity(0.35) : Color(.systemGray5))
            )
            .scaleEffect(pressed ? 0.94 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !pressed {
                            pressed = true
                            onPress(true)
                        }
                    }
                    .onEnded { _ in
                        pressed = false
                        onPress(false)
                    }
            )
    }
}
