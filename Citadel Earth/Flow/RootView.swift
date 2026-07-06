import SwiftUI

struct RootView: View {

    @StateObject private var coordinator = RootCoordinator()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch coordinator.stage {
            case .launching:
                LoadingIndicatorView()
            case let .portal(destination):
                PortalScreen(destination: destination)
                    .ignoresSafeArea()
                    .statusBarHidden(true)
            case .game:
                AppHomeView()
            }
        }
        .task { coordinator.start() }
    }
}

struct LoadingIndicatorView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ProgressView()
                .progressViewStyle(.circular)
                .tint(.white)
                .scaleEffect(1.4)
        }
    }
}
