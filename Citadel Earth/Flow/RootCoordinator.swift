import SwiftUI
import Combine

@MainActor
final class RootCoordinator: ObservableObject {

    enum Stage: Equatable {
        case launching
        case portal(destination: String)
        case game
    }

    @Published private(set) var stage: Stage = .launching

    private let storage = AccessStorage.shared
    private var didStart = false

    func start() {
        guard !didStart else { return }
        didStart = true

        if storage.hasToken, let destination = storage.destination, !destination.isEmpty {
            stage = .portal(destination: destination)
            if !storage.reviewRequested {
                storage.reviewRequested = true
                ReviewPrompt.present()
            }
            return
        }

        Task { await resolveRemotely() }
    }

    private func resolveRemotely() async {
        let outcome = await AccessService.shared.resolve()
        switch outcome {
        case let .granted(token, destination):
            storage.persist(token: token, destination: destination)
            stage = .portal(destination: destination)
        case .passthrough, .failed:
            OrientationGate.shared.lockPortrait()
            stage = .game
        }
    }
}
