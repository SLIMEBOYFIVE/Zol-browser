import Foundation

/// Maps a gamepad button to one or more keyboard keys that will be injected.
struct GamepadMapping: Codable, Equatable, Hashable {
    var button: GamepadButton
    var keys: [String]          // e.g. ["ArrowLeft"], ["KeyW"], ["Space"]
}

enum GamepadButton: String, Codable, CaseIterable, Identifiable {
    case dpadUp, dpadDown, dpadLeft, dpadRight
    case buttonA, buttonB, buttonX, buttonY
    case leftShoulder, rightShoulder
    case leftTrigger, rightTrigger
    case start, select
    case leftStick, rightStick   // click

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dpadUp: return "D-Pad ↑"
        case .dpadDown: return "D-Pad ↓"
        case .dpadLeft: return "D-Pad ←"
        case .dpadRight: return "D-Pad →"
        case .buttonA: return "A (South)"
        case .buttonB: return "B (East)"
        case .buttonX: return "X (West)"
        case .buttonY: return "Y (North)"
        case .leftShoulder: return "L1"
        case .rightShoulder: return "R1"
        case .leftTrigger: return "L2"
        case .rightTrigger: return "R2"
        case .start: return "Start"
        case .select: return "Select"
        case .leftStick: return "L3"
        case .rightStick: return "R3"
        }
    }
}

struct GamepadProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var mappings: [GamepadMapping]

    init(id: UUID = UUID(), name: String, mappings: [GamepadMapping] = GamepadProfile.defaultMappings) {
        self.id = id
        self.name = name
        self.mappings = mappings
    }

    static let defaultMappings: [GamepadMapping] = [
        .init(button: .dpadUp, keys: ["ArrowUp"]),
        .init(button: .dpadDown, keys: ["ArrowDown"]),
        .init(button: .dpadLeft, keys: ["ArrowLeft"]),
        .init(button: .dpadRight, keys: ["ArrowRight"]),
        .init(button: .buttonA, keys: ["Space"]),
        .init(button: .buttonB, keys: ["KeyX"]),
        .init(button: .buttonX, keys: ["KeyZ"]),
        .init(button: .buttonY, keys: ["KeyC"]),
        .init(button: .leftShoulder, keys: ["KeyQ"]),
        .init(button: .rightShoulder, keys: ["KeyE"]),
        .init(button: .start, keys: ["Enter"]),
        .init(button: .select, keys: ["Escape"]),
    ]
}
