import SwiftUI

struct SettingsView: View {

    @EnvironmentObject private var statistics: StatisticsStore
    @AppStorage(SettingsKey.haptics) private var hapticsEnabled = true
    @AppStorage(SettingsKey.reduceMotion) private var reduceMotion = false

    @State private var showResetConfirm = false

    var body: some View {
        ZStack {
            SpaceBackdrop(
                top: Color(hex: 0x0A1430),
                bottom: Color(hex: 0x02060F),
                glowA: Color(hex: 0x3FA0B0),
                glowB: Color(hex: 0x2E6FB0)
            )

            ScrollView {
                VStack(spacing: 16) {
                    SettingsToggleRow(
                        icon: "iphone.radiowaves.left.and.right",
                        tint: Color(hex: 0x7FD4FF),
                        title: "Haptics",
                        subtitle: "Vibration feedback on blocks and events",
                        isOn: $hapticsEnabled
                    )

                    SettingsToggleRow(
                        icon: "sparkles",
                        tint: Color(hex: 0xC8A2FF),
                        title: "Reduce Motion",
                        subtitle: "Calm the animated starfield background",
                        isOn: $reduceMotion
                    )

                    Button(role: .destructive, action: { showResetConfirm = true }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Reset all progress")
                                .font(.headline.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .foregroundStyle(Color(hex: 0xFF5630))
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color(hex: 0xFF5630).opacity(0.5), lineWidth: 1.5)
                        )
                    }
                    .padding(.top, 8)
                }
                .padding(20)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Reset all progress?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Reset everything", role: .destructive) {
                statistics.resetAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears statistics and locked levels. This cannot be undone.")
        }
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(tint.opacity(0.18)).frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(tint)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(tint)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.1), .white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
    }
}
