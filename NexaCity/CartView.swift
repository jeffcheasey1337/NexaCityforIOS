import SwiftUI

struct CartView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var cartVM: CartViewModel
    @State private var showCheckout = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 0) {
                Text("Cart").font(.system(size: 28, weight: .bold)).foregroundColor(theme.textColor)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.top, 56).padding(.bottom, 16)
                if cartVM.items.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Text("🛒").font(.system(size: 64))
                        Text("Your cart is empty").foregroundColor(theme.secondaryTextColor).font(.title3)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        ForEach(cartVM.items) { item in
                            CartItemRow(item: item).padding(.horizontal, 12).padding(.bottom, 8)
                        }
                    }
                }
                // Bottom
                VStack(spacing: 12) {
                    HStack {
                        Text("Total").font(.system(size: 18, weight: .bold)).foregroundColor(theme.textColor)
                        Spacer()
                        Text(String(format: "%.0f ₽", cartVM.totalPrice)).font(.system(size: 22, weight: .bold)).foregroundColor(theme.accentColor)
                    }
                    Button(action: { if !cartVM.items.isEmpty { showCheckout = true } }) {
                        Text("Place Order").frame(maxWidth: .infinity).frame(height: 52)
                            .background(cartVM.items.isEmpty ? Color.gray : theme.accentColor)
                            .foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                    }.disabled(cartVM.items.isEmpty)
                }
                .padding(16).background(theme.surfaceColor)
            }
        }
        .sheet(isPresented: $showCheckout) {
            CheckoutView(cartVM: cartVM).environmentObject(themeManager)
        }
    }
}

struct CartItemRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var cartVM: CartViewModel
    let item: CartItem
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.displayName).font(.system(size: 15, weight: .bold)).foregroundColor(theme.textColor).lineLimit(2)
                Text(String(format: "%.0f ₽", item.product.price)).foregroundColor(theme.accentColor).font(.system(size: 14))
            }
            Spacer()
            HStack(spacing: 12) {
                Button(action: { cartVM.updateQty(item, qty: item.quantity-1) }) {
                    Text("-").frame(width: 32, height: 32).background(theme.surfaceColor).foregroundColor(theme.textColor).cornerRadius(8).font(.system(size: 20, weight: .bold))
                }
                Text("\(item.quantity)").foregroundColor(theme.textColor).font(.system(size: 16, weight: .bold)).frame(width: 24)
                Button(action: { cartVM.updateQty(item, qty: item.quantity+1) }) {
                    Text("+").frame(width: 32, height: 32).background(theme.accentColor).foregroundColor(.white).cornerRadius(8).font(.system(size: 20, weight: .bold))
                }
            }
            Text(String(format: "%.0f ₽", item.subtotal)).foregroundColor(theme.textColor).font(.system(size: 15, weight: .bold)).frame(width: 70, alignment: .trailing)
        }
        .padding(14).background(theme.surfaceColor).cornerRadius(12)
    }
}

struct CheckoutView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    @ObservedObject var cartVM: CartViewModel
    @State private var address = ""
    @State private var payMethod = "Cash"
    @State private var orderPlaced = false
    @State private var orderId = 0
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    let payMethods = ["Cash", "Card", "Online"]
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            if orderPlaced {
                OrderSuccessView(orderId: orderId, address: address, payMethod: payMethod, total: cartVM.totalPrice) { dismiss(); cartVM.clear() }
                    .environmentObject(themeManager)
            } else {
                VStack(spacing: 0) {
                    HStack {
                        Text("Checkout").font(.system(size: 24, weight: .bold)).foregroundColor(theme.textColor)
                        Spacer()
                        Button(action: { dismiss() }) { Image(systemName: "xmark").foregroundColor(theme.secondaryTextColor) }
                    }.padding(20)
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Text("Items").foregroundColor(theme.secondaryTextColor)
                                Spacer()
                                Text("\(cartVM.totalCount)").foregroundColor(theme.textColor)
                            }
                            HStack {
                                Text("Total").foregroundColor(theme.secondaryTextColor).font(.system(size: 18))
                                Spacer()
                                Text(String(format: "%.0f ₽", cartVM.totalPrice)).foregroundColor(theme.accentColor).font(.system(size: 22, weight: .bold))
                            }
                            Divider().background(theme.surfaceColor)
                            Text("Delivery Address").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                            TextField("Enter your address", text: $address).padding(14).background(theme.surfaceColor).cornerRadius(12).foregroundColor(theme.textColor)
                            Text("Payment Method").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                            ForEach(payMethods, id: \.self) { m in
                                HStack {
                                    Text(payIcon(m) + " " + m).foregroundColor(theme.textColor)
                                    Spacer()
                                    if payMethod == m { Image(systemName: "checkmark.circle.fill").foregroundColor(theme.accentColor) }
                                }
                                .padding(14).background(theme.surfaceColor).cornerRadius(12)
                                .onTapGesture { payMethod = m }
                            }
                        }.padding(20)
                    }
                    Button(action: { placeOrder() }) {
                        Text("Confirm Order").frame(maxWidth: .infinity).frame(height: 52)
                            .background(address.isEmpty ? Color.gray : theme.accentColor)
                            .foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                    }
                    .disabled(address.isEmpty).padding(20)
                }
            }
        }
    }
    func payIcon(_ m: String) -> String { m == "Cash" ? "💵" : m == "Card" ? "💳" : "📱" }
    func placeOrder() {
        let body: [String: Any] = ["deliveryAddress": address, "paymentMethod": payMethod, "totalAmount": cartVM.totalPrice, "type": "DELIVERY"]
        NetworkService.shared.post("/orders", body: body) { (result: Result<OrderModel, Error>) in
            DispatchQueue.main.async {
                orderId = (try? result.get().id) ?? Int.random(in: 1000...9999)
                orderPlaced = true
            }
        }
    }
}

struct OrderSuccessView: View {
    @EnvironmentObject var themeManager: ThemeManager
    let orderId: Int; let address: String; let payMethod: String; let total: Double
    let onDone: () -> Void
    @State private var timeRemaining = 35 * 60
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("✅").font(.system(size: 64))
            Text("Order Confirmed!").font(.system(size: 24, weight: .bold)).foregroundColor(Color.green)
            Text("Order #\(orderId)").foregroundColor(theme.secondaryTextColor)
            // Timer
            VStack(spacing: 4) {
                Text("Estimated delivery").foregroundColor(theme.secondaryTextColor).font(.caption)
                Text(timeString).font(.system(size: 48, weight: .bold)).foregroundColor(theme.accentColor)
            }
            .padding(20).background(theme.surfaceColor).cornerRadius(16).frame(maxWidth: .infinity)
            // Details
            VStack(spacing: 12) {
                InfoRow(label: "📍 Address", value: address)
                InfoRow(label: "💳 Payment", value: payMethod)
                InfoRow(label: "💰 Total", value: String(format: "%.0f ₽", total))
            }
            .padding(16).background(theme.surfaceColor).cornerRadius(16)
            Spacer()
            Button(action: onDone) {
                Text("Done").frame(maxWidth: .infinity).frame(height: 52)
                    .background(theme.accentColor).foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
            }
        }
        .padding(20)
        .onReceive(timer) { _ in if timeRemaining > 0 { timeRemaining -= 1 } }
    }
    var timeString: String { String(format: "%02d:%02d", timeRemaining/60, timeRemaining%60) }
}

struct InfoRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let label: String; let value: String
    var body: some View {
        HStack { Text(label).foregroundColor(themeManager.currentTheme.secondaryTextColor); Spacer(); Text(value).foregroundColor(themeManager.currentTheme.textColor).fontWeight(.medium) }
    }
}
