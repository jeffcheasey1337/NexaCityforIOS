import SwiftUI
import PhotosUI

struct SettingsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var notifOrders = UserDefaults.standard.bool(forKey: "notif_orders")
    @State private var notifTaxi = UserDefaults.standard.bool(forKey: "notif_taxi")
    @State private var notifPromo = UserDefaults.standard.bool(forKey: "notif_promo")
    @State private var notifSocial = UserDefaults.standard.bool(forKey: "notif_social")
    @State private var analytics = UserDefaults.standard.bool(forKey: "analytics")
    @State private var locationServices = true
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack {
                        Text("Settings").font(.system(size: 28, weight: .bold)).foregroundColor(theme.textColor)
                        Spacer()
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill").foregroundColor(theme.secondaryTextColor).font(.system(size: 24))
                        }
                    }.padding(.top, 20)
                    // Profile card
                    HStack(spacing: 16) {
                        ZStack(alignment: .bottomTrailing) {
                            Group {
                                if let img = selectedImage {
                                    Image(uiImage: img).resizable().aspectRatio(contentMode: .fill)
                                } else {
                                    Circle().fill(theme.accentColor).overlay(Text("👤").font(.system(size: 32)))
                                }
                            }
                            .frame(width: 72, height: 72).clipShape(Circle())
                            Button(action: { showImagePicker = true }) {
                                Image(systemName: "camera.fill").font(.system(size: 11)).foregroundColor(.white)
                                    .frame(width: 24, height: 24).background(theme.accentColor).clipShape(Circle())
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(SessionManager.shared.userName ?? "User").font(.system(size: 18, weight: .bold)).foregroundColor(theme.textColor)
                            Text(SessionManager.shared.userEmail ?? "").foregroundColor(theme.secondaryTextColor).font(.subheadline)
                            Text("Tap avatar to change").foregroundColor(theme.accentColor).font(.caption)
                        }
                        Spacer()
                    }
                    .padding(16).background(theme.surfaceColor).cornerRadius(16)
                    // Appearance
                    SettingSection(title: "APPEARANCE") {
                        VStack(spacing: 0) {
                            ForEach(Array(ThemeManager.AppTheme.allCases.enumerated()), id: \.element) { idx, t in
                                Button(action: { themeManager.setTheme(t) }) {
                                    HStack(spacing: 14) {
                                        Circle().fill(t.bgColor).frame(width: 36, height: 36)
                                            .overlay(Circle().stroke(t == themeManager.currentTheme ? theme.accentColor : Color.gray.opacity(0.3), lineWidth: 2))
                                        Text(t.displayName).foregroundColor(theme.textColor).font(.system(size: 15))
                                        Spacer()
                                        if t == themeManager.currentTheme {
                                            Image(systemName: "checkmark.circle.fill").foregroundColor(theme.accentColor)
                                        }
                                    }.padding(.vertical, 14).padding(.horizontal, 16)
                                }
                                if idx < ThemeManager.AppTheme.allCases.count - 1 {
                                    Divider().background(Color.gray.opacity(0.2)).padding(.leading, 16)
                                }
                            }
                        }
                        .background(theme.surfaceColor).cornerRadius(16)
                    }
                    // Notifications
                    SettingSection(title: "NOTIFICATIONS") {
                        VStack(spacing: 0) {
                            SettingToggle(icon: "📦", title: "Order updates", value: $notifOrders) { UserDefaults.standard.set(notifOrders, forKey: "notif_orders") }
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingToggle(icon: "🚖", title: "Taxi updates", value: $notifTaxi) { UserDefaults.standard.set(notifTaxi, forKey: "notif_taxi") }
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingToggle(icon: "🎁", title: "Promo offers", value: $notifPromo) { UserDefaults.standard.set(notifPromo, forKey: "notif_promo") }
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingToggle(icon: "👥", title: "Social activity", value: $notifSocial) { UserDefaults.standard.set(notifSocial, forKey: "notif_social") }
                        }
                        .background(theme.surfaceColor).cornerRadius(16)
                    }
                    // Privacy
                    SettingSection(title: "PRIVACY") {
                        VStack(spacing: 0) {
                            SettingToggle(icon: "📊", title: "Analytics", value: $analytics) { UserDefaults.standard.set(analytics, forKey: "analytics") }
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingToggle(icon: "📍", title: "Location services", value: $locationServices) {}
                        }
                        .background(theme.surfaceColor).cornerRadius(16)
                    }
                    // About
                    SettingSection(title: "ABOUT") {
                        VStack(spacing: 0) {
                            SettingRow(icon: "ℹ️", title: "Version", value: "1.0.0")
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingRow(icon: "📄", title: "Privacy Policy", value: "")
                            Divider().background(Color.gray.opacity(0.2)).padding(.leading, 56)
                            SettingRow(icon: "⭐", title: "Rate App", value: "")
                        }
                        .background(theme.surfaceColor).cornerRadius(16)
                    }
                    // App info
                    Text("NexaCity v1.0.0 • Made with ❤️").foregroundColor(theme.secondaryTextColor).font(.caption).frame(maxWidth: .infinity, alignment: .center)
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage) { img in
                if let data = img.jpegData(compressionQuality: 0.8) {
                    let url = FileManager.default.temporaryDirectory.appendingPathComponent("avatar.jpg")
                    try? data.write(to: url)
                    UserDefaults.standard.set(url.absoluteString, forKey: "avatar_url")
                }
            }
        }
    }
}

struct SettingSection<Content: View>: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 12, weight: .semibold)).foregroundColor(themeManager.currentTheme.secondaryTextColor).tracking(1)
            content
        }
    }
}

struct SettingToggle: View {
    @EnvironmentObject var themeManager: ThemeManager
    let icon: String; let title: String
    @Binding var value: Bool
    let onChange: () -> Void
    var body: some View {
        HStack(spacing: 14) {
            Text(icon).font(.system(size: 20)).frame(width: 32)
            Text(title).foregroundColor(themeManager.currentTheme.textColor).font(.system(size: 15))
            Spacer()
            Toggle("", isOn: $value).labelsHidden().tint(themeManager.currentTheme.accentColor).onChange(of: value) { _ in onChange() }
        }.padding(.vertical, 12).padding(.horizontal, 16)
    }
}

struct SettingRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let icon: String; let title: String; let value: String
    var body: some View {
        HStack(spacing: 14) {
            Text(icon).font(.system(size: 20)).frame(width: 32)
            Text(title).foregroundColor(themeManager.currentTheme.textColor).font(.system(size: 15))
            Spacer()
            if !value.isEmpty { Text(value).foregroundColor(themeManager.currentTheme.secondaryTextColor).font(.system(size: 14)) }
            Image(systemName: "chevron.right").foregroundColor(themeManager.currentTheme.secondaryTextColor).font(.system(size: 12))
        }.padding(.vertical, 14).padding(.horizontal, 16)
    }
}
