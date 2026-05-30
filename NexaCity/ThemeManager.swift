import SwiftUI

class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme = AppTheme(rawValue: UserDefaults.standard.string(forKey: "theme") ?? "dark") ?? .dark
    
    enum AppTheme: String, CaseIterable {
        case dark, amoled, blue, purple, light
        var displayName: String {
            switch self { case .dark: return "🌑 Dark"; case .amoled: return "⬛ Amoled"; case .blue: return "🔵 Ocean Blue"; case .purple: return "🟣 Purple"; case .light: return "☀️ Light" }
        }
        var bgColor: Color {
            switch self { case .dark: return Color(hex:"121212"); case .amoled: return .black; case .blue: return Color(hex:"0A1628"); case .purple: return Color(hex:"12001A"); case .light: return .white }
        }
        var surfaceColor: Color {
            switch self { case .dark: return Color(hex:"1E1E1E"); case .amoled: return Color(hex:"0A0A0A"); case .blue: return Color(hex:"0F2040"); case .purple: return Color(hex:"1E0030"); case .light: return Color(hex:"F5F5F5") }
        }
        var accentColor: Color {
            switch self { case .blue: return Color(hex:"0091EA"); case .purple: return Color(hex:"7C4DFF"); default: return Color(hex:"2979FF") }
        }
        var textColor: Color { self == .light ? .black : .white }
        var secondaryTextColor: Color { self == .light ? Color(hex:"555555") : Color(hex:"888888") }
    }
    
    var colorScheme: ColorScheme? { currentTheme == .light ? .light : .dark }
    
    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: "theme")
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a,r,g,b) = (255,(int>>8)*17,(int>>4&0xF)*17,(int&0xF)*17)
        case 6: (a,r,g,b) = (255,int>>16,int>>8&0xFF,int&0xFF)
        case 8: (a,r,g,b) = (int>>24,int>>16&0xFF,int>>8&0xFF,int&0xFF)
        default: (a,r,g,b) = (255,0,0,0)
        }
        self.init(.sRGB,red:Double(r)/255,green:Double(g)/255,blue:Double(b)/255,opacity:Double(a)/255)
    }
}
