import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var themeManager: ThemeManager
    @State private var email = ""
    @State private var password = ""
    @State private var isRegister = false
    @State private var name = ""
    
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 60)
                    // Logo
                    VStack(spacing: 8) {
                        Text("🏙️").font(.system(size: 64))
                        Text("NexaCity").font(.system(size: 32, weight: .bold)).foregroundColor(theme.textColor)
                        Text("Your super app").foregroundColor(theme.secondaryTextColor).font(.subheadline)
                    }
                    .padding(.bottom, 20)
                    // Form
                    VStack(spacing: 16) {
                        if isRegister {
                            NexaTextField(placeholder: "Your name", text: $name, icon: "person")
                        }
                        NexaTextField(placeholder: "Email", text: $email, icon: "envelope", keyboardType: .emailAddress)
                        NexaTextField(placeholder: "Password", text: $password, icon: "lock", isSecure: true)
                    }
                    .padding(.horizontal, 24)
                    // Error
                    if let err = authVM.errorMessage {
                        Text(err).foregroundColor(.red).font(.caption).padding(.horizontal)
                    }
                    // Button
                    Button(action: { isRegister ? authVM.register(name: name, email: email, password: password) : authVM.login(email: email, password: password) }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12).fill(theme.accentColor).frame(height: 52)
                            if authVM.isLoading { ProgressView().tint(.white) }
                            else { Text(isRegister ? "Create Account" : "Sign In").foregroundColor(.white).fontWeight(.bold) }
                        }
                    }
                    .disabled(authVM.isLoading)
                    .padding(.horizontal, 24)
                    // Toggle
                    Button(action: { isRegister.toggle(); authVM.errorMessage = nil }) {
                        Text(isRegister ? "Already have account? Sign In" : "Don't have account? Sign Up")
                            .foregroundColor(theme.accentColor).font(.subheadline)
                    }
                    Spacer()
                }
            }
        }
    }
}

struct NexaTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = ""
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            if !icon.isEmpty { Image(systemName: icon).foregroundColor(themeManager.currentTheme.secondaryTextColor).frame(width: 20) }
            if isSecure { SecureField(placeholder, text: $text).foregroundColor(themeManager.currentTheme.textColor) }
            else { TextField(placeholder, text: $text).foregroundColor(themeManager.currentTheme.textColor).keyboardType(keyboardType).autocapitalization(.none) }
        }
        .padding(14)
        .background(themeManager.currentTheme.surfaceColor)
        .cornerRadius(12)
    }
}
