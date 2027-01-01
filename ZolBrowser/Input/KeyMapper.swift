import Foundation
import Combine

final class KeyMapper: ObservableObject {
    @Published var profiles: [GamepadProfile] = []
    @Published var activeProfileID: UUID?

    private let profilesKey = "zol.gamepadProfiles"
    private let activeKey = "zol.activeGamepadProfile"

    init() {
        load()
        if profiles.isEmpty {
            let defaultProfile = GamepadProfile(name: "Default (Arrows + Space)")
            profiles = [defaultProfile]
            activeProfileID = defaultProfile.id
            save()
        }
        if activeProfileID == nil {
            activeProfileID = profiles.first?.id
        }
    }

    var activeProfile: GamepadProfile? {
        guard let id = activeProfileID else { return profiles.first }
        return profiles.first { $0.id == id } ?? profiles.first
    }

    func keys(for button: GamepadButton) -> [String] {
        activeProfile?.mappings.first { $0.button == button }?.keys ?? []
    }

    func setKeys(_ keys: [String], for button: GamepadButton) {
        guard let profileID = activeProfileID,
              let pIdx = profiles.firstIndex(where: { $0.id == profileID }) else { return }

        if let mIdx = profiles[pIdx].mappings.firstIndex(where: { $0.button == button }) {
            profiles[pIdx].mappings[mIdx].keys = keys
        } else {
            profiles[pIdx].mappings.append(GamepadMapping(button: button, keys: keys))
        }
        save()
    }

    func addProfile(name: String) {
        let profile = GamepadProfile(name: name)
        profiles.append(profile)
        activeProfileID = profile.id
        save()
    }

    func deleteProfile(id: UUID) {
        profiles.removeAll { $0.id == id }
        if activeProfileID == id {
            activeProfileID = profiles.first?.id
        }
        save()
    }

    func selectProfile(id: UUID) {
        activeProfileID = id
        UserDefaults.standard.set(id.uuidString, forKey: activeKey)
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: profilesKey),
           let decoded = try? JSONDecoder().decode([GamepadProfile].self, from: data) {
            profiles = decoded
        }
        if let str = UserDefaults.standard.string(forKey: activeKey),
           let id = UUID(uuidString: str) {
            activeProfileID = id
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: profilesKey)
        }
        if let id = activeProfileID {
            UserDefaults.standard.set(id.uuidString, forKey: activeKey)
        }
    }
}
