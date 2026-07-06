import SwiftUI

struct PortalScreen: View {

    let destination: String

    var body: some View {
        PortalBridge(destination: destination)
            .ignoresSafeArea()
            .statusBarHidden(true)
            .onAppear { OrientationGate.shared.allowAll() }
            .onDisappear { OrientationGate.shared.lockPortrait() }
    }
}

private struct PortalBridge: UIViewControllerRepresentable {

    let destination: String

    func makeUIViewController(context: Context) -> PortalViewController {
        PortalViewController(destination: destination)
    }

    func updateUIViewController(_ controller: PortalViewController, context: Context) {}
}
