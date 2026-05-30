import SwiftUI

struct RegisterFormView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var city: String = ""
    @State private var showConfirm = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var body: some View {
        NavigationView {
            ZStack {
                theme.bgColor.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 16)
                        Text("Registration Form")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(theme.textColor)
                        Text("Fill in your details below")
                            .foregroundColor(theme.secondaryTextColor)
                            .font(.subheadline)
                        VStack(spacing: 14) {
                            Pr5Field(label: "Full Name", placeholder: "e.g. Ilya Dmitriev", icon: "person", text: $name)
                            Pr5Field(label: "Email", placeholder: "e.g. ilya@nexacity.ru", icon: "envelope", text: $email, keyboardType: .emailAddress)
                            Pr5Field(label: "Phone", placeholder: "e.g. +7 999 000-00-00", icon: "phone", text: $phone, keyboardType: .phonePad)
                            Pr5Field(label: "City", placeholder: "e.g. Moscow", icon: "mappin", text: $city)
                        }
                        .padding(.horizontal, 20)
                        Button(action: { showConfirm = true }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(allFilled ? theme.accentColor : theme.surfaceColor)
                                    .frame(height: 52)
                                Text("Review & Confirm")
                                    .foregroundColor(allFilled ? .white : theme.secondaryTextColor)
                                    .fontWeight(.bold)
                            }
                        }
                        .disabled(!allFilled)
                        .padding(.horizontal, 20)
                        .sheet(isPresented: $showConfirm) {
                            RegisterConfirmView(name: name, email: email, phone: phone, city: city)
                                .environmentObject(themeManager)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    var allFilled: Bool { !name.isEmpty && !email.isEmpty && !phone.isEmpty && !city.isEmpty }
}

struct Pr5Field: View {
    let label: String
    let placeholder: String
    let icon: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(themeManager.currentTheme.secondaryTextColor)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(themeManager.currentTheme.accentColor)
                    .frame(width: 20)
                TextField(placeholder, text: $text)
                    .foregroundColor(themeManager.currentTheme.textColor)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
            }
            .padding(14)
            .background(themeManager.currentTheme.surfaceColor)
            .cornerRadius(12)
        }
    }
}

struct RegisterConfirmView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let name: String
    let email: String
    let phone: String
    let city: String
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer().frame(height: 20)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundColor(theme.accentColor)
                Text("Confirm Your Details")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(theme.textColor)
                Text("Please review the information you entered")
                    .foregroundColor(theme.secondaryTextColor)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                VStack(spacing: 0) {
                    ConfirmRow(icon: "person", label: "Full Name", value: name)
                    Divider()
                    ConfirmRow(icon: "envelope", label: "Email", value: email)
                    Divider()
                    ConfirmRow(icon: "phone", label: "Phone", value: phone)
                    Divider()
                    ConfirmRow(icon: "mappin", label: "City", value: city)
                }
                .background(theme.surfaceColor)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                Spacer()
                VStack(spacing: 12) {
                    Button(action: { dismiss() }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(theme.accentColor)
                                .frame(height: 52)
                            Text("Confirm & Submit")
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                        }
                    }
                    .padding(.horizontal, 20)
                    Button(action: { dismiss() }) {
                        Text("Go Back & Edit")
                            .foregroundColor(theme.accentColor)
                            .fontWeight(.medium)
                    }
                }
                .padding(.bottom, 32)
            }
        }
    }
}

struct ConfirmRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let icon: String
    let label: String
    let value: String
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(themeManager.currentTheme.accentColor)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(themeManager.currentTheme.secondaryTextColor)
                Text(value)
                    .foregroundColor(themeManager.currentTheme.textColor)
                    .fontWeight(.medium)
            }
            Spacer()
        }
        .padding(16)
    }
}
