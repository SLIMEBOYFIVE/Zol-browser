import SwiftUI

struct GamepadView: View {
    var onButton: (_ button: GamepadButton, _ down: Bool) -> Void
    var onDismiss: () -> Void

    @EnvironmentObject var keyMapper: KeyMapper
    @EnvironmentObject var settings: AppSettings
    @State private var showMapper = false

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(keyMapper.activeProfile?.name ?? "Gamepad")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button { showMapper = true } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 4)

            HStack(alignment: .center, spacing: 24) {
                VStack(spacing: 4) {
                    padButton(.dpadUp)
                    HStack(spacing: 4) {
                        padButton(.dpadLeft)
                        Color.clear.frame(width: 36, height: 36)
                        padButton(.dpadRight)
                    }
                    padButton(.dpadDown)
                }

                Spacer()

                VStack(spacing: 4) {
                    padButton(.buttonY)
                    HStack(spacing: 4) {
                        padButton(.buttonX)
                        Color.clear.frame(width: 36, height: 36)
                        padButton(.buttonB)
                    }
                    padButton(.buttonA)
                }
            }

            HStack(spacing: 16) {
                shoulder(.leftShoulder, label: "L1")
                shoulder(.leftTrigger, label: "L2")
                Spacer()
                padButton(.select, compact: true)
                padButton(.start, compact: true)
                Spacer()
                shoulder(.rightTrigger, label: "R2")
                shoulder(.rightShoulder, label: "R1")
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, 8)
        .sheet(isPresented: $showMapper) {
            GamepadMapperView()
                .environmentObject(keyMapper)
        }
    }

    @ViewBuilder
    private func padButton(_ button: GamepadButton, compact: Bool = false) -> some View {
        GamepadButtonView(button: button, compact: compact) { down in
            if settings.hapticFeedback && down {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            onButton(button, down)
        }
    }

    private func shoulder(_ button: GamepadButton, label: String) -> some View {
        GamepadButtonView(button: button, compact: true, forceLabel: label) { down in
            if settings.hapticFeedback && down {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            onButton(button, down)
        }
    }
}

private struct GamepadButtonView: View {
    let button: GamepadButton
    var compact: Bool = false
    var forceLabel: String? = nil
    let onPress: (Bool) -> Void

    @State private var pressed = false

    private var label: String {
        if let forceLabel { return forceLabel }
        switch button {
        case .dpadUp: return "▲"
        case .dpadDown: return "▼"
        case .dpadLeft: return "◀"
        case .dpadRight: return "▶"
        case .buttonA: return "A"
        case .buttonB: return "B"
        case .buttonX: return "X"
        case .buttonY: return "Y"
        case .start: return "Start"
        case .select: return "Select"
        default: return button.displayName
        }
    }

    var body: some View {
        Text(label)
            .font(.system(size: compact ? 12 : 16, weight: .bold, design: .rounded))
            .frame(width: compact ? 52 : 44, height: compact ? 32 : 44)
            .background(
                Circle()
                    .fill(pressed ? Color.accentColor : Color(.systemGray4))
                    .opacity(compact && (button == .start || button == .select) ? 0.7 : 1)
            )
            .scaleEffect(pressed ? 0.9 : 1)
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

struct GamepadMapperView: View {
    @EnvironmentObject var keyMapper: KeyMapper
    @Environment(\.dismiss) private var dismiss
    @State private var editingButton: GamepadButton?
    @State private var tempKeys: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Active Profile") {
                    Picker("Profile", selection: Binding(
                        get: { keyMapper.activeProfileID },
                        set: { if let id = $0 { keyMapper.selectProfile(id: id) } }
                    )) {
                        ForEach(keyMapper.profiles) { p in
                            Text(p.name).tag(Optional(p.id))
                        }
                    }
                    Button("New Profile…") {
                        keyMapper.addProfile(name: "Profile \(keyMapper.profiles.count + 1)")
                    }
                }

                Section("Button → Key Mapping") {
                    ForEach(GamepadButton.allCases) { button in
                        let keys = keyMapper.keys(for: button)
                        Button {
                            editingButton = button
                            tempKeys = keys.joined(separator: ",")
                        } label: {
                            HStack {
                                Text(button.displayName)
                                Spacer()
                                Text(keys.isEmpty ? "—" : keys.joined(separator: " + "))
                                    .foregroundStyle(.secondary)
                                    .font(.system(.body, design: .monospaced))
                            }
                        }
                    }
                }

                Section {
                    Text("Use standard KeyboardEvent codes: ArrowUp, KeyW, Space, Enter, Escape, Digit1, etc.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Map Gamepad")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Map \(editingButton?.displayName ?? "")", isPresented: Binding(
                get: { editingButton != nil },
                set: { if !$0 { editingButton = nil } }
            )) {
                TextField("Keys (comma separated)", text: $tempKeys)
                Button("Save") {
                    if let button = editingButton {
                        let keys = tempKeys
                            .split(separator: ",")
                            .map { $0.trimmingCharacters(in: .whitespaces) }
                            .filter { !$0.isEmpty }
                        keyMapper.setKeys(keys, for: button)
                    }
                    editingButton = nil
                }
                Button("Cancel", role: .cancel) { editingButton = nil }
            } message: {
                Text("Example: ArrowLeft or KeyA,Space")
            }
        }
    }
}
