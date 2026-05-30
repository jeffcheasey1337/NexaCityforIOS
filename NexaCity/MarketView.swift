import SwiftUI
import Kingfisher

class CartViewModel: ObservableObject {
    @Published var items: [CartItem] = []
    var totalCount: Int { items.reduce(0) { $0 + $1.quantity } }
    var totalPrice: Double { items.reduce(0) { $0 + $1.subtotal } }
    
    func add(_ product: ProductModel) {
        if let i = items.firstIndex(where: { $0.product.id == product.id }) {
            items[i].quantity += 1
        } else {
            items.append(CartItem(product: product, quantity: 1))
        }
    }
    func remove(_ item: CartItem) { items.removeAll { $0.id == item.id } }
    func updateQty(_ item: CartItem, qty: Int) {
        if let i = items.firstIndex(where: { $0.id == item.id }) {
            if qty <= 0 { items.remove(at: i) } else { items[i].quantity = qty }
        }
    }
    func clear() { items.removeAll() }
}

struct MarketView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var cartVM: CartViewModel
    @State private var products: [ProductModel] = []
    @State private var search = ""
    @State private var selectedProduct: ProductModel?
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var filtered: [ProductModel] { search.isEmpty ? products : products.filter { $0.displayName.lowercased().contains(search.lowercased()) } }
    
    var body: some View {
        NavigationView {
            ZStack {
                theme.bgColor.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Search
                    HStack(spacing: 10) {
                        Text("🔍").font(.system(size: 16))
                        TextField("Search products...", text: $search)
                            .foregroundColor(theme.textColor).autocapitalization(.none)
                    }
                    .padding(12).background(theme.surfaceColor).cornerRadius(12)
                    .padding(.horizontal, 16).padding(.top, 56).padding(.bottom, 12)
                    // Grid
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(filtered) { product in
                                MarketProductCard(product: product) {
                                    cartVM.add(product)
                                }
                                .onTapGesture { selectedProduct = product }
                            }
                        }
                        .padding(.horizontal, 12).padding(.bottom, 100)
                    }
                }
            }
        }
        .sheet(item: $selectedProduct) { product in
            ProductDetailSheet(product: product).environmentObject(cartVM).environmentObject(themeManager)
        }
        .onAppear { loadProducts() }
    }
    
    func loadProducts() {
        NetworkService.shared.request("/products?page=1") { (result: Result<[ProductModel], Error>) in
            if case .success(let p) = result { DispatchQueue.main.async { products = p } }
        }
    }
}

struct MarketProductCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let product: ProductModel
    let onAdd: () -> Void
    @State private var added = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let url = product.imageUrl, let u = URL(string: url) {
                    KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 140).clipped()
                } else {
                    Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 140)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(product.displayName).font(.system(size: 13, weight: .bold)).foregroundColor(theme.textColor).lineLimit(2)
                if let old = product.oldPrice, old > product.price {
                    Text(String(format: "%.0f ₽", old)).strikethrough().foregroundColor(theme.secondaryTextColor).font(.system(size: 11))
                }
                HStack {
                    Text(String(format: "%.0f ₽", product.price)).font(.system(size: 15, weight: .bold)).foregroundColor(theme.accentColor)
                    Spacer()
                    Button(action: { onAdd(); added = true; DispatchQueue.main.asyncAfter(deadline: .now()+1.5) { added = false } }) {
                        Text(added ? "✓" : "+").frame(width: 32, height: 32)
                            .background(added ? Color.green : theme.accentColor).foregroundColor(.white).cornerRadius(8).font(.system(size: 18, weight: .bold))
                    }
                }
            }.padding(10)
        }
        .background(theme.surfaceColor).cornerRadius(12)
    }
}

struct ProductDetailSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var cartVM: CartViewModel
    @Environment(\.dismiss) var dismiss
    let product: ProductModel
    @State private var added = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 0) {
                if let url = product.imageUrl, let u = URL(string: url) {
                    KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 260).clipped()
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text(product.displayName).font(.system(size: 22, weight: .bold)).foregroundColor(theme.textColor)
                    if let brand = product.brand { Text(brand).foregroundColor(theme.secondaryTextColor) }
                    HStack {
                        Text(String(format: "%.0f ₽", product.price)).font(.system(size: 28, weight: .bold)).foregroundColor(theme.accentColor)
                        if let old = product.oldPrice, old > product.price {
                            Text(String(format: "%.0f ₽", old)).strikethrough().foregroundColor(theme.secondaryTextColor).font(.system(size: 18))
                        }
                    }
                    Spacer()
                    Button(action: { cartVM.add(product); added = true; DispatchQueue.main.asyncAfter(deadline: .now()+0.5) { dismiss() } }) {
                        Text(added ? "✓ Added to Cart" : "Add to Cart").frame(maxWidth: .infinity).frame(height: 52)
                            .background(added ? Color.green : theme.accentColor).foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                    }
                }
                .padding(20)
            }
        }
    }
}
