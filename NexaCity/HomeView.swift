import SwiftUI
import Kingfisher

struct HomeView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var products: [ProductModel] = []
    @State private var restaurants: [RestaurantModel] = []
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(greeting).foregroundColor(theme.secondaryTextColor).font(.subheadline)
                        Text(SessionManager.shared.userName ?? "NexaCity").font(.system(size: 24, weight: .bold)).foregroundColor(theme.textColor)
                    }
                    Spacer()
                    Text("🔔").font(.system(size: 24))
                }
                .padding(.horizontal, 16).padding(.top, 56).padding(.bottom, 16)
                // Search
                HStack(spacing: 10) {
                    Text("🔍").font(.system(size: 18))
                    Text("Search anything...").foregroundColor(theme.secondaryTextColor)
                    Spacer()
                }
                .padding(14).background(theme.surfaceColor).cornerRadius(12)
                .padding(.horizontal, 16).padding(.bottom, 20)
                // Quick actions
                HStack(spacing: 8) {
                    QuickActionCard(icon: "🍔", title: "Food", color: Color(hex:"FF6B35"))
                    QuickActionCard(icon: "🛍️", title: "Market", color: Color(hex:"2979FF"))
                    QuickActionCard(icon: "🚖", title: "Taxi", color: Color(hex:"FFD700"))
                    QuickActionCard(icon: "🏡", title: "Rental", color: Color(hex:"4CAF50"))
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
                // Promo
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("🎁 First order free!").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                        Text("Use promo NEXA2026").foregroundColor(.white.opacity(0.8)).font(.subheadline)
                    }
                    Spacer()
                    Text("🎉").font(.system(size: 48))
                }
                .padding(16).background(theme.accentColor).cornerRadius(16)
                .padding(.horizontal, 16).padding(.bottom, 24)
                // Products
                SectionHeader(title: "🔥 Featured Products", action: "See all")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(products) { p in
                            ProductCard(product: p)
                        }
                    }.padding(.horizontal, 16)
                }
                .padding(.bottom, 24)
                // Restaurants
                SectionHeader(title: "🍽️ Restaurants", action: "See all")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(restaurants) { r in
                            RestaurantCard(restaurant: r)
                        }
                    }.padding(.horizontal, 16)
                }
                .padding(.bottom, 100)
            }
        }
        .background(theme.bgColor.ignoresSafeArea())
        .onAppear { loadData() }
    }
    
    var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning! ☀️" : h < 18 ? "Good afternoon! 👋" : "Good evening! 🌙"
    }
    
    func loadData() {
        NetworkService.shared.request("/products?page=1") { (result: Result<[ProductModel], Error>) in
            if case .success(let p) = result { DispatchQueue.main.async { products = Array(p.prefix(6)) } }
        }
        NetworkService.shared.request("/restaurants") { (result: Result<[RestaurantModel], Error>) in
            if case .success(let r) = result { DispatchQueue.main.async { restaurants = Array(r.prefix(5)) } }
        }
    }
}

struct QuickActionCard: View {
    let icon: String; let title: String; let color: Color
    var body: some View {
        VStack(spacing: 6) {
            Text(icon).font(.system(size: 28))
            Text(title).font(.system(size: 12)).foregroundColor(.white)
        }
        .frame(maxWidth: .infinity).frame(height: 70)
        .background(color.opacity(0.2)).cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.3), lineWidth: 1))
    }
}

struct SectionHeader: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String; let action: String
    var body: some View {
        HStack {
            Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(themeManager.currentTheme.textColor)
            Spacer()
            Text(action + " →").foregroundColor(themeManager.currentTheme.accentColor).font(.subheadline)
        }.padding(.horizontal, 16).padding(.bottom, 8)
    }
}

struct ProductCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let product: ProductModel
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let url = product.imageUrl, let u = URL(string: url) {
                KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(width: 140, height: 120).clipped()
            } else {
                Rectangle().fill(Color.gray.opacity(0.3)).frame(width: 140, height: 120)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(product.displayName).font(.system(size: 12, weight: .bold)).foregroundColor(themeManager.currentTheme.textColor).lineLimit(2)
                Text(String(format: "%.0f ₽", product.price)).font(.system(size: 13, weight: .bold)).foregroundColor(themeManager.currentTheme.accentColor)
            }.padding(8)
        }
        .frame(width: 140).background(themeManager.currentTheme.surfaceColor).cornerRadius(12)
    }
}

struct RestaurantCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let restaurant: RestaurantModel
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let url = restaurant.imageUrl, let u = URL(string: url) {
                KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(width: 180, height: 140).clipped()
            } else {
                Rectangle().fill(Color.gray.opacity(0.3)).frame(width: 180, height: 140)
            }
            LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .bottom, endPoint: .center)
            VStack(alignment: .leading, spacing: 2) {
                Text(restaurant.name).font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                HStack(spacing: 4) {
                    Text("⭐").font(.system(size: 11))
                    Text(String(format: "%.1f", restaurant.rating ?? 4.5)).foregroundColor(Color(hex:"FFD700")).font(.system(size: 11))
                    Text("• \(restaurant.deliveryTimeMin ?? 20)-\(restaurant.deliveryTimeMax ?? 35) min").foregroundColor(.white.opacity(0.8)).font(.system(size: 11))
                }
            }.padding(10)
        }
        .frame(width: 180, height: 140).cornerRadius(12)
    }
}
