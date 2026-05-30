import SwiftUI
import Kingfisher
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var themeManager: ThemeManager
    @State private var user: UserModel?
    @State private var orders: [OrderModel] = []
    @State private var selectedOrder: OrderModel?
    @State private var showSettings = false
    @State private var avatarUrl: String? = UserDefaults.standard.string(forKey: "avatar_url")
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Avatar
                    VStack(spacing: 12) {
                        ZStack(alignment: .bottomTrailing) {
                            Group {
                                if let img = selectedImage {
                                    Image(uiImage: img).resizable().aspectRatio(contentMode: .fill)
                                } else if let url = avatarUrl, let u = URL(string: url) {
                                    KFImage(u).resizable().aspectRatio(contentMode: .fill)
                                } else {
                                    Circle().fill(theme.accentColor).overlay(Text("👤").font(.system(size: 40)))
                                }
                            }
                            .frame(width: 96, height: 96).clipShape(Circle())
                            Button(action: { showImagePicker = true }) {
                                Image(systemName: "camera.fill").font(.system(size: 12)).foregroundColor(.white)
                                    .frame(width: 28, height: 28).background(theme.accentColor).clipShape(Circle())
                            }
                        }
                        Text(user?.name ?? SessionManager.shared.userName ?? "User")
                            .font(.system(size: 22, weight: .bold)).foregroundColor(theme.textColor)
                        Text(user?.email ?? SessionManager.shared.userEmail ?? "")
                            .foregroundColor(theme.secondaryTextColor).font(.subheadline)
                    }
                    .padding(.top, 56).padding(.bottom, 24)
                    // Stats
                    HStack(spacing: 12) {
                        StatCard(title: "Level \(user?.level ?? 1)", subtitle: "Level", color: theme.accentColor)
                        StatCard(title: "\(user?.nexaCoins ?? 0)", subtitle: "NexaCoins", color: Color(hex:"FFD700"))
                    }
                    .padding(.horizontal, 16).padding(.bottom, 20)
                    // Active ride
                    if let rideClass = UserDefaults.standard.string(forKey: "active_ride_class") {
                        ActiveRideCard(cls: rideClass, price: UserDefaults.standard.double(forKey: "active_ride_price"), to: UserDefaults.standard.string(forKey: "active_ride_to") ?? "")
                            .padding(.horizontal, 16).padding(.bottom, 16).environmentObject(themeManager)
                    }
                    // Action buttons
                    HStack(spacing: 12) {
                        ProfileActionButton(icon: "⚙️", title: "Settings") { showSettings = true }
                        ProfileActionButton(icon: "🔔", title: "Alerts") {}
                    }
                    .padding(.horizontal, 16).padding(.bottom, 20)
                    // Orders
                    HStack {
                        Text("My Orders").font(.system(size: 18, weight: .bold)).foregroundColor(theme.textColor)
                        Spacer()
                    }.padding(.horizontal, 16).padding(.bottom, 8)
                    if orders.isEmpty {
                        Text("No orders yet").foregroundColor(theme.secondaryTextColor).padding()
                    } else {
                        ForEach(orders) { order in
                            OrderRow(order: order).onTapGesture { selectedOrder = order }
                                .padding(.horizontal, 12).padding(.bottom, 8)
                        }
                    }
                    // Logout
                    Button(action: { authVM.logout() }) {
                        Text("Sign Out").frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.red).foregroundColor(.white).cornerRadius(12)
                            .font(.system(size: 17, weight: .bold))
                    }
                    .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 100)
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView().environmentObject(themeManager).environmentObject(authVM)
        }
        .sheet(item: $selectedOrder) { order in
            OrderDetailView(order: order).environmentObject(themeManager)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage) { img in
                if let data = img.jpegData(compressionQuality: 0.8) {
                    let url = FileManager.default.temporaryDirectory.appendingPathComponent("avatar.jpg")
                    try? data.write(to: url)
                    avatarUrl = url.absoluteString
                    UserDefaults.standard.set(url.absoluteString, forKey: "avatar_url")
                }
            }
        }
        .onAppear { loadData() }
    }
    
    func loadData() {
        NetworkService.shared.request("/users/me") { (result: Result<UserModel, Error>) in
            if case .success(let u) = result { DispatchQueue.main.async { user = u } }
        }
        NetworkService.shared.request("/orders/my") { (result: Result<[OrderModel], Error>) in
            if case .success(let o) = result { DispatchQueue.main.async { orders = o } }
        }
    }
}

struct StatCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String; let subtitle: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(title).font(.system(size: 20, weight: .bold)).foregroundColor(color)
            Text(subtitle).font(.caption).foregroundColor(themeManager.currentTheme.secondaryTextColor)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 16)
        .background(themeManager.currentTheme.surfaceColor).cornerRadius(12)
    }
}

struct ProfileActionButton: View {
    @EnvironmentObject var themeManager: ThemeManager
    let icon: String; let title: String; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack { Text(icon); Text(title).foregroundColor(themeManager.currentTheme.textColor).font(.system(size: 15)) }
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(themeManager.currentTheme.surfaceColor).cornerRadius(12)
        }
    }
}

struct ActiveRideCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showTracking = false
    let cls: String; let price: Double; let to: String
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var body: some View {
        HStack {
            Text("🚖").font(.system(size: 24))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(cls) → \(to)").font(.system(size: 14, weight: .bold)).foregroundColor(theme.textColor).lineLimit(1)
                Text(String(format: "%.0f ₽ • Active ride", price)).foregroundColor(Color.green).font(.caption)
            }
            Spacer()
            Text("Track →").foregroundColor(theme.accentColor).font(.system(size: 13))
        }
        .padding(14).background(Color.green.opacity(0.1))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.green.opacity(0.3), lineWidth: 1))
        .cornerRadius(12)
        .onTapGesture { showTracking = true }
        .sheet(isPresented: $showTracking) {
            TaxiTrackingView(cls: cls, price: price, from: "My location", to: to).environmentObject(themeManager)
        }
    }
}

struct OrderRow: View {
    @EnvironmentObject var themeManager: ThemeManager
    let order: OrderModel
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var statusColor: Color {
        switch order.status {
        case "DELIVERED": return .green
        case "CANCELLED": return .red
        case "PREPARING","DELIVERING": return .orange
        default: return theme.accentColor
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Order #\(order.id)").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                Spacer()
                Text(order.status ?? "PENDING").foregroundColor(statusColor).font(.system(size: 13, weight: .bold))
            }
            if !order.displayAddress.isEmpty { Text(order.displayAddress).foregroundColor(theme.secondaryTextColor).font(.system(size: 13)) }
            Text(String(format: "%.0f ₽", order.displayTotal)).foregroundColor(theme.accentColor).font(.system(size: 15, weight: .bold))
        }
        .padding(14).background(theme.surfaceColor).cornerRadius(12)
    }
}

struct OrderDetailView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let order: OrderModel
    @State private var fullOrder: OrderModel?
    @State private var timeRemaining: Int = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var isActive: Bool { order.status != "DELIVERED" && order.status != "CANCELLED" }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Order #\(order.id)").font(.system(size: 22, weight: .bold)).foregroundColor(theme.textColor)
                        Spacer()
                        Text(order.status ?? "PENDING").foregroundColor(.orange).font(.system(size: 14, weight: .bold))
                    }.padding(.top, 20)
                    if isActive {
                        VStack(spacing: 4) {
                            Text("Estimated delivery").foregroundColor(theme.secondaryTextColor).font(.caption)
                            Text(timeRemaining > 0 ? String(format: "%02d:%02d", timeRemaining/60, timeRemaining%60) : "Arriving soon!")
                                .font(.system(size: 40, weight: .bold)).foregroundColor(theme.accentColor)
                        }
                        .frame(maxWidth: .infinity).padding(20).background(theme.surfaceColor).cornerRadius(16)
                    }
                    // Items
                    if let items = fullOrder?.items, !items.isEmpty {
                        Text("Items").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                        ForEach(items) { item in
                            HStack {
                                Text(item.productTitle ?? "Product #\(item.productId ?? 0)").foregroundColor(theme.textColor).font(.system(size: 14))
                                Spacer()
                                Text("x\(item.quantity)").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                                Text(String(format: "%.0f ₽", item.subtotal)).foregroundColor(theme.accentColor).font(.system(size: 14, weight: .bold))
                            }
                            .padding(12).background(theme.surfaceColor).cornerRadius(10)
                        }
                    }
                    // Details
                    VStack(spacing: 12) {
                        InfoRow(label: "📍 Address", value: order.displayAddress)
                        InfoRow(label: "💳 Payment", value: order.paymentMethod ?? "Cash")
                        InfoRow(label: "💰 Total", value: String(format: "%.0f ₽", order.displayTotal))
                    }
                    .padding(16).background(theme.surfaceColor).cornerRadius(16)
                    Button(action: { dismiss() }) {
                        Text("Close").frame(maxWidth: .infinity).frame(height: 52)
                            .background(theme.accentColor).foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                    }
                }.padding(20)
            }
        }
        .onAppear {
            // Загрузить детали заказа
            NetworkService.shared.request("/orders/\(order.id)") { (result: Result<OrderModel, Error>) in
                if case .success(let o) = result { DispatchQueue.main.async { fullOrder = o } }
            }
            // Рассчитать оставшееся время
            let key = "order_time_\(order.id)"
            let startTime = UserDefaults.standard.double(forKey: key)
            if startTime == 0 {
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: key)
                timeRemaining = 35 * 60
            } else {
                let elapsed = Int(Date().timeIntervalSince1970 - startTime)
                timeRemaining = max(0, 35 * 60 - elapsed)
            }
        }
        .onReceive(timer) { _ in if timeRemaining > 0 && isActive { timeRemaining -= 1 } }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    let onPick: (UIImage) -> Void
    @Environment(\.dismiss) var dismiss
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ p: ImagePicker) { parent = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img; parent.onPick(img) }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}
