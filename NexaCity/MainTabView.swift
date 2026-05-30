import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var cartVM = CartViewModel()
    @State private var selectedTab = 0
    
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView().tag(0)
                MarketView().environmentObject(cartVM).tag(1)
                FoodView().tag(2)
                TaxiView().tag(3)
                RentalView().tag(4)
                CartView().environmentObject(cartVM).tag(5)
                ProfileView().tag(6)
                NewsView().tag(7)
                RegisterFormView().tag(8)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            // Custom bottom bar
            HStack(spacing: 0) {
                ForEach(tabs.indices, id: \.self) { i in
                    Button(action: { selectedTab = i }) {
                        VStack(spacing: 2) {
                            Text(tabs[i].icon).font(.system(size: 22))
                            Text(tabs[i].title).font(.system(size: 10)).foregroundColor(selectedTab == i ? theme.accentColor : theme.secondaryTextColor)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(selectedTab == i ? theme.accentColor.opacity(0.1) : Color.clear)
                    }
                }
            }
            .background(theme.surfaceColor)
            .shadow(color: .black.opacity(0.2), radius: 8, y: -2)
        }
        .ignoresSafeArea(edges: .bottom)
    }
    
    let tabs = [
        (icon: "🏠", title: "Home"),
        (icon: "🛍️", title: "Market"),
        (icon: "🍔", title: "Food"),
        (icon: "🚖", title: "Taxi"),
        (icon: "🏡", title: "Rental"),
        (icon: "🛒", title: "Cart"),
        (icon: "👤", title: "Profile"),
        (icon: "📰", title: "News"),
        (icon: "📝", title: "Register")
    ]
}
