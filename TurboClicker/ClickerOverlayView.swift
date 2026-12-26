import SwiftUI

struct ClickerOverlayView: View {
    @ObservedObject var clickerVM: AutoClickerViewModel
    @State private var pulseScale: CGFloat = 1.0
    @State private var touchLocation: CGPoint = .zero

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Touch capture layer
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                if clickerVM.followTouch {
                                    let pt = value.location
                                    clickerVM.targetPoint = pt
                                    touchLocation = pt
                                }
                            }
                            .onEnded { value in
                                if !clickerVM.followTouch {
                                    let pt = value.location
                                    clickerVM.targetPoint = pt
                                    touchLocation = pt
                                }
                            }
                    )
                    .allowsHitTesting(true)

                // Crosshair at target point
                if let target = clickerVM.targetPoint {
                    // Ripple effect
                    Circle()
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                        .frame(width: 60, height: 60)
                        .scaleEffect(pulseScale)
                        .opacity(2 - Double(pulseScale))
                        .position(target)

                    // Crosshair lines
                    Path { path in
                        // Horizontal
                        path.move(to: CGPoint(x: target.x - 15, y: target.y))
                        path.addLine(to: CGPoint(x: target.x - 5, y: target.y))
                        path.move(to: CGPoint(x: target.x + 5, y: target.y))
                        path.addLine(to: CGPoint(x: target.x + 15, y: target.y))
                        // Vertical
                        path.move(to: CGPoint(x: target.x, y: target.y - 15))
                        path.addLine(to: CGPoint(x: target.x, y: target.y - 5))
                        path.move(to: CGPoint(x: target.x, y: target.y + 5))
                        path.addLine(to: CGPoint(x: target.x, y: target.y + 15))
                    }
                    .stroke(Color.orange, lineWidth: 2)

                    // Center dot
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 4, height: 4)
                        .position(target)

                    // CPS counter near target
                    Text("\(Int(clickerVM.cps)) CPS")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .foregroundColor(.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.7))
                        )
                        .position(x: target.x + 30, y: target.y - 20)
                }

                // Click counter floating badge
                VStack {
                    HStack {
                        Spacer()
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 6, height: 6)
                                .scaleEffect(pulseScale > 1.5 ? 1.2 : 1.0)
                            Text("\(clickerVM.sessionClicks)")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.8))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.orange.opacity(0.5), lineWidth: 1)
                                )
                        )
                        .padding(.trailing, 12)
                    }
                    .padding(.top, 8)
                    Spacer()
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulseScale = 2.0
            }
        }
        .allowsHitTesting(clickerVM.targetPoint == nil || clickerVM.followTouch)
    }
}
