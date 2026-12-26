import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("customAppName") var customAppName: String = "TurboClicker"
    @State private var nameInput: String = ""
    @State private var showIconChanged = false
    @State private var selectedIcon: AppIconOption = .default_icon

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {

                        // App Name Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("App Name", systemImage: "textformat")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.orange)

                            Text("Change the display name shown in the browser header.")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)

                            HStack(spacing: 10) {
                                TextField("Enter app name", text: $nameInput)
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.08))
                                    )

                                Button(action: {
                                    let trimmed = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
                                    if !trimmed.isEmpty {
                                        customAppName = trimmed
                                    }
                                }) {
                                    Text("Save")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.black)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(Color.orange)
                                        )
                                }
                            }

                            if customAppName != "TurboClicker" {
                                Button(action: {
                                    customAppName = "TurboClicker"
                                    nameInput = "TurboClicker"
                                }) {
                                    Label("Reset to default", systemImage: "arrow.counterclockwise")
                                        .font(.system(size: 13))
                                        .foregroundColor(.orange.opacity(0.8))
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.05))
                        )

                        // App Icon Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("App Icon", systemImage: "app.badge")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.orange)

                            Text("Choose an icon for the home screen. Changes apply instantly.")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)

                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                ForEach(AppIconOption.allCases, id: \.self) { icon in
                                    IconPickerCell(
                                        icon: icon,
                                        isSelected: selectedIcon == icon
                                    ) {
                                        selectedIcon = icon
                                        changeAppIcon(to: icon)
                                    }
                                }
                            }

                            if showIconChanged {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Icon updated!")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.green)
                                }
                                .transition(.opacity)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.05))
                        )

                        // Preview Section
                        VStack(spacing: 8) {
                            Text("Preview")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.gray)

                            HStack(spacing: 12) {
                                // Icon preview
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(selectedIcon.previewColor)
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Image(systemName: selectedIcon.symbolName)
                                            .font(.system(size: 26, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                    .shadow(color: selectedIcon.previewColor.opacity(0.4), radius: 8)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(customAppName)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("v1.0 • Auto Clicker Browser")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }

                                Spacer()
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.05))
                            )
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Customize")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.orange)
                        .fontWeight(.semibold)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color(white: 0.1), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .onAppear {
            nameInput = customAppName
            selectedIcon = currentAppIcon()
        }
    }

    private func changeAppIcon(to icon: AppIconOption) {
        let iconName: String? = icon == .default_icon ? nil : icon.rawValue
        UIApplication.shared.setAlternateIconName(iconName) { error in
            DispatchQueue.main.async {
                if error == nil {
                    withAnimation { showIconChanged = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { showIconChanged = false }
                    }
                }
            }
        }
    }

    private func currentAppIcon() -> AppIconOption {
        if let name = UIApplication.shared.alternateIconName,
           let icon = AppIconOption(rawValue: name) {
            return icon
        }
        return .default_icon
    }
}

enum AppIconOption: String, CaseIterable {
    case default_icon = "Default"
    case dark = "IconDark"
    case blue = "IconBlue"
    case green = "IconGreen"
    case red = "IconRed"
    case purple = "IconPurple"

    var displayName: String {
        switch self {
        case .default_icon: return "Orange"
        case .dark: return "Dark"
        case .blue: return "Blue"
        case .green: return "Green"
        case .red: return "Red"
        case .purple: return "Purple"
        }
    }

    var symbolName: String {
        "cursorarrow.click.2"
    }

    var previewColor: Color {
        switch self {
        case .default_icon: return .orange
        case .dark: return Color(white: 0.2)
        case .blue: return .blue
        case .green: return .green
        case .red: return .red
        case .purple: return .purple
        }
    }
}

struct IconPickerCell: View {
    let icon: AppIconOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(icon.previewColor)
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: icon.symbolName)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? Color.orange : Color.clear, lineWidth: 3)
                    )
                    .shadow(color: isSelected ? icon.previewColor.opacity(0.5) : .clear, radius: 6)

                Text(icon.displayName)
                    .font(.system(size: 11, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .orange : .gray)
            }
        }
    }
}
