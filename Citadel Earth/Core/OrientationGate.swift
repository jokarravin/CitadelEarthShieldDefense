import UIKit

final class OrientationGate {

    static let shared = OrientationGate()

    private(set) var mask: UIInterfaceOrientationMask = .portrait

    private init() {}

    func lockPortrait() {
        apply(.portrait)
    }

    func allowAll() {
        apply([.portrait, .landscapeLeft, .landscapeRight])
    }

    private func apply(_ newMask: UIInterfaceOrientationMask) {
        mask = newMask
        guard let scene = activeScene() else { return }
        let preferences = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: newMask)
        scene.requestGeometryUpdate(preferences) { _ in }
        scene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
    }

    private func activeScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes
        if let active = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            return active
        }
        return scenes.compactMap { $0 as? UIWindowScene }.first
    }
}
