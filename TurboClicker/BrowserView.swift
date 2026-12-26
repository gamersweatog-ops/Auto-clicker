import SwiftUI

struct BrowserView: View {
    @StateObject private var browserVM = BrowserViewModel()
    @StateObject private var clickerVM = AutoClickerViewModel()
    @State private var showClickerPanel = false
    @State private var showSettings = false
    @State private var urlText = "https://www.google.com"
    @AppStorage("customAppName") var customAppName: String = "TurboClicker"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Navigation bar
                HStack(spacing: 8) {
                    Button(action: { browserVM.goBack() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(browserVM.canGoBack ? .white : .gray)
                    }
                    .disabled(!browserVM.canGoBack)

                    Button(action: { browserVM.goForward() }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(browserVM.canGoForward ? .white : .gray)
                    }
                    .disabled(!browserVM.canGoForward)

                    // URL bar
                    HStack {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.green)
                            .opacity(browserVM.currentURL?.hasPrefix("https") == true ? 1 : 0)

                        TextField("Search or enter URL", text: $urlText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .onSubmit {
                                browserVM.loadURL(urlText)
                            }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)

                    Button(action: {
                        if browserVM.isLoading {
                            browserVM.stopLoading()
                        } else {
                            browserVM.reload()
                        }
                    }) {
                        Image(systemName: browserVM.isLoading ? "xmark" : "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    // Settings button
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    // Auto clicker toggle
                    Button(action: { showClickerPanel.toggle() }) {
                        ZStack {
                            Circle()
                                .fill(clickerVM.isRunning ? Color.red : Color.orange)
                                .frame(width: 32, height: 32)

                            Image(systemName: "cursorarrow.click.2")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(white: 0.12))

                // Loading bar
                if browserVM.isLoading {
                    GeometryReader { geo in
                        Rectangle()
                            .fill(Color.orange)
                            .frame(width: geo.size.width * browserVM.loadingProgress, height: 2)
                            .animation(.linear(duration: 0.3), value: browserVM.loadingProgress)
                    }
                    .frame(height: 2)
                }

                // Web view
                ZStack {
                    WebViewRepresentable(viewModel: browserVM, clickerVM: clickerVM)
                        .onChange(of: browserVM.currentURL) { newURL in
                            if let url = newURL {
                                urlText = url
                            }
                        }

                    // Clicker crosshair overlay
                    if clickerVM.isRunning {
                        ClickerOverlayView(clickerVM: clickerVM)
                    }
                }

                // Auto clicker panel
                if showClickerPanel {
                    AutoClickerPanelView(clickerVM: clickerVM)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showClickerPanel)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onAppear {
            browserVM.loadURL(urlText)
        }
    }
}
