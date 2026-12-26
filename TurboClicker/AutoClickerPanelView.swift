import SwiftUI

struct AutoClickerPanelView: View {
    @ObservedObject var clickerVM: AutoClickerViewModel

    var body: some View {
        VStack(spacing: 12) {
            // Handle bar
            Capsule()
                .fill(Color.white.opacity(0.3))
                .frame(width: 40, height: 4)
                .padding(.top, 8)

            // Title
            HStack {
                Image(systemName: "cursorarrow.click.2")
                    .foregroundColor(.orange)
                Text("Auto Clicker")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                // Status badge
                Text(clickerVM.isRunning ? "ACTIVE" : "READY")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(clickerVM.isRunning ? .red : .green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill((clickerVM.isRunning ? Color.red : Color.green).opacity(0.2))
                    )
            }

            // CPS Slider
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Speed")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                    Spacer()
                    Text("\(Int(clickerVM.cps)) CPS")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.orange)
                }

                Slider(value: $clickerVM.cps, in: clickerVM.cpsRange, step: 1) {
                    Text("CPS")
                }
                .accentColor(.orange)
                .onChange(of: clickerVM.cps) { _ in
                    clickerVM.updateInterval()
                }

                HStack {
                    Text("1")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Spacer()
                    Text("100")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            // Click mode selector
            VStack(alignment: .leading, spacing: 6) {
                Text("Click Mode")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.gray)

                HStack(spacing: 8) {
                    ForEach(AutoClickerViewModel.ClickMode.allCases, id: \.self) { mode in
                        Button(action: { clickerVM.clickMode = mode }) {
                            Text(mode.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(clickerVM.clickMode == mode ? .black : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(clickerVM.clickMode == mode ? Color.orange : Color.white.opacity(0.1))
                                )
                        }
                    }
                }
            }

            // Target mode
            HStack {
                Toggle(isOn: $clickerVM.followTouch) {
                    HStack(spacing: 6) {
                        Image(systemName: clickerVM.followTouch ? "hand.tap.fill" : "scope")
                            .foregroundColor(.orange)
                        VStack(alignment: .leading) {
                            Text(clickerVM.followTouch ? "Follow Touch" : "Fixed Point")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text(clickerVM.followTouch ? "Clicks where you hold" : "Tap to set click point")
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .tint(.orange)
            }

            // Stats row
            HStack(spacing: 16) {
                StatBox(title: "Clicks", value: "\(clickerVM.sessionClicks)", color: .orange)
                StatBox(title: "Peak CPS", value: String(format: "%.0f", clickerVM.peakCPS), color: .red)
                StatBox(title: "Interval", value: String(format: "%.1fms", 1000.0 / clickerVM.cps), color: .blue)
            }

            // Action buttons
            HStack(spacing: 12) {
                Button(action: { clickerVM.reset() }) {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                }

                Button(action: { clickerVM.toggle() }) {
                    Label(clickerVM.isRunning ? "Stop" : "Start", systemImage: clickerVM.isRunning ? "stop.fill" : "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(clickerVM.isRunning ? Color.red : Color.orange)
                        )
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(white: 0.1))
                .shadow(color: .black.opacity(0.5), radius: 20)
        )
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.1))
        )
    }
}
