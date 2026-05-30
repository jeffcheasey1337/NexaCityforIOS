import SwiftUI
import Kingfisher

struct FoodView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var restaurants: [RestaurantModel] = []
    @State private var selected: RestaurantModel?
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Restaurants").font(.system(size: 28, weight: .bold)).foregroundColor(theme.textColor)
                        .padding(.horizontal, 16).padding(.top, 56).padding(.bottom, 16)
                    ForEach(restaurants) { r in
                        RestaurantRow(restaurant: r).onTapGesture { selected = r }.padding(.horizontal, 12).padding(.bottom, 8)
                    }
                    Spacer().frame(height: 100)
                }
            }
        }
        .sheet(item: $selected) { r in
            RestaurantDetailSheet(restaurant: r).environmentObject(themeManager)
        }
        .onAppear { loadRestaurants() }
    }
    
    func loadRestaurants() {
        NetworkService.shared.request("/restaurants") { (result: Result<[RestaurantModel], Error>) in
            if case .success(let r) = result { DispatchQueue.main.async { restaurants = r } }
        }
    }
}

struct RestaurantRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let restaurant: RestaurantModel
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let url = restaurant.imageUrl, let u = URL(string: url) {
                KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 180).clipped()
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(restaurant.name).font(.system(size: 18, weight: .bold)).foregroundColor(theme.textColor)
                Text(restaurant.cuisineType ?? "").foregroundColor(theme.secondaryTextColor).font(.subheadline)
                HStack(spacing: 12) {
                    Label(String(format: "%.1f", restaurant.rating ?? 4.5), systemImage: "star.fill").foregroundColor(Color(hex:"FFD700")).font(.system(size: 13))
                    Text("\(restaurant.deliveryTimeMin ?? 20)-\(restaurant.deliveryTimeMax ?? 35) min").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                    Text("Min: \(Int(restaurant.minOrder ?? 0)) ₽").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                }
            }.padding(12)
        }
        .background(theme.surfaceColor).cornerRadius(16)
    }
}

struct RestaurantDetailSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let restaurant: RestaurantModel
    @State private var menuItems: [MenuItemModel] = []
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    if let url = restaurant.imageUrl, let u = URL(string: url) {
                        KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 220).clipped()
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(restaurant.name).font(.system(size: 24, weight: .bold)).foregroundColor(theme.textColor)
                        Text(restaurant.cuisineType ?? "").foregroundColor(theme.secondaryTextColor)
                        Text("Menu").font(.system(size: 20, weight: .bold)).foregroundColor(theme.textColor).padding(.top, 8)
                        ForEach(menuItems) { item in
                            MenuItemRow(item: item)
                        }
                    }.padding(16)
                    Spacer().frame(height: 40)
                }
            }
        }
        .onAppear { loadMenu() }
    }
    
    func loadMenu() {
        NetworkService.shared.request("/restaurants/\(restaurant.id)/menu") { (result: Result<[MenuItemModel], Error>) in
            if case .success(let m) = result { DispatchQueue.main.async { menuItems = m } }
        }
    }
}

struct MenuItemRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let item: MenuItemModel
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        HStack(spacing: 12) {
            if let url = item.imageUrl, let u = URL(string: url) {
                KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(width: 70, height: 70).clipped().cornerRadius(8)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(.system(size: 15, weight: .bold)).foregroundColor(theme.textColor)
                if let desc = item.description { Text(desc).foregroundColor(theme.secondaryTextColor).font(.caption).lineLimit(2) }
                Text(String(format: "%.0f ₽", item.price)).foregroundColor(theme.accentColor).font(.system(size: 15, weight: .bold))
            }
            Spacer()
        }
        .padding(12).background(theme.surfaceColor).cornerRadius(12).padding(.bottom, 4)
    }
}
