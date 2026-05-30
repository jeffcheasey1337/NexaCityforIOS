import SwiftUI
import Kingfisher
import WebKit

struct RentalView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var rentals: [RentalModel] = []
    @State private var selected: RentalModel?
    @State private var selectedType: String? = nil
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    let types = ["All", "Apartment", "Villa", "House", "Studio"]
    
    var filtered: [RentalModel] {
        guard let t = selectedType, t != "All" else { return rentals }
        return rentals.filter { $0.type == t }
    }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("Rentals").font(.system(size: 28, weight: .bold)).foregroundColor(theme.textColor)
                    Spacer()
                    Text("Filter").foregroundColor(theme.accentColor).font(.subheadline)
                }
                .padding(.horizontal, 16).padding(.top, 56).padding(.bottom, 12)
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(types, id: \.self) { t in
                            let active = (selectedType == t) || (t == "All" && selectedType == nil)
                            Text(t).font(.system(size: 13)).foregroundColor(active ? .white : theme.textColor)
                                .padding(.horizontal, 16).padding(.vertical, 8)
                                .background(active ? theme.accentColor : theme.surfaceColor)
                                .cornerRadius(20)
                                .onTapGesture { selectedType = t == "All" ? nil : t }
                        }
                    }.padding(.horizontal, 16)
                }.padding(.bottom, 12)
                ScrollView(showsIndicators: false) {
                    ForEach(filtered) { r in
                        RentalCard(rental: r).onTapGesture { selected = r }.padding(.horizontal, 12).padding(.bottom, 8)
                    }
                    Spacer().frame(height: 100)
                }
            }
        }
        .sheet(item: $selected) { r in
            RentalDetailView(rental: r).environmentObject(themeManager)
        }
        .onAppear { loadRentals() }
    }
    
    func loadRentals() {
        NetworkService.shared.request("/rentals") { (result: Result<[RentalModel], Error>) in
            if case .success(let r) = result { DispatchQueue.main.async { rentals = r } }
        }
    }
}

struct RentalCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let rental: RentalModel
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let url = rental.imageUrl, let u = URL(string: url) {
                    KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 180).clipped()
                } else {
                    Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 180)
                }
                if let t = rental.type {
                    Text(t).font(.system(size: 12)).foregroundColor(.white)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(theme.accentColor).cornerRadius(8).padding(10)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(rental.title).font(.system(size: 17, weight: .bold)).foregroundColor(theme.textColor)
                    Spacer()
                }
                if let addr = rental.address {
                    Text("📍 \(addr)").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                }
                HStack {
                    Text("\(rental.rooms ?? 1) rooms • \(Int((Double(rental.maxGuests ?? 4)) * 10)) m²").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                    Spacer()
                    Text(String(format: "%.0f ₽/night", rental.pricePerDay ?? 0)).font(.system(size: 17, weight: .bold)).foregroundColor(theme.accentColor)
                }
                Button(action: {}) {
                    Text("View Details").frame(maxWidth: .infinity).frame(height: 44)
                        .background(theme.accentColor).foregroundColor(.white).cornerRadius(10).font(.system(size: 14, weight: .bold))
                }
            }.padding(14)
        }
        .background(theme.surfaceColor).cornerRadius(16)
    }
}

struct RentalDetailView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let rental: RentalModel
    @State private var checkin = ""
    @State private var checkout = ""
    @State private var showCheckin = false
    @State private var showCheckout = false
    @State private var booked = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var price: Double { rental.pricePerDay ?? 0 }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Photo
                    if let url = rental.imageUrl, let u = URL(string: url) {
                        KFImage(u).resizable().aspectRatio(contentMode: .fill).frame(height: 260).clipped()
                    }
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(rental.title).font(.system(size: 22, weight: .bold)).foregroundColor(theme.textColor)
                            Spacer()
                            if let t = rental.type {
                                Text(t).font(.system(size: 12)).foregroundColor(theme.accentColor)
                                    .padding(.horizontal, 10).padding(.vertical, 4).background(theme.accentColor.opacity(0.15)).cornerRadius(8)
                            }
                        }
                        HStack {
                            Text("\(rental.rooms ?? 1) rooms").foregroundColor(theme.secondaryTextColor)
                            Spacer()
                            Text(String(format: "%.0f ₽/night", price)).font(.system(size: 20, weight: .bold)).foregroundColor(theme.accentColor)
                        }
                        if let desc = rental.description {
                            Text(desc).foregroundColor(theme.secondaryTextColor).font(.system(size: 14))
                        }
                        // Amenities
                        HStack(spacing: 8) {
                            ForEach(["📶 WiFi","🅿️ Parking","❄️ AC","🍳 Kitchen"], id: \.self) { a in
                                Text(a).font(.system(size: 12)).foregroundColor(theme.secondaryTextColor)
                                    .padding(.horizontal, 10).padding(.vertical, 6).background(theme.surfaceColor).cornerRadius(8)
                            }
                        }
                        // Map
                        Text("Location").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                        RentalMapView().frame(height: 180).cornerRadius(12)
                        // Dates
                        Text("Select dates").font(.system(size: 16, weight: .bold)).foregroundColor(theme.textColor)
                        HStack(spacing: 12) {
                            DatePickerButton(label: checkin.isEmpty ? "📅 Check-in" : "📅 \(checkin)", isSelected: !checkin.isEmpty) {
                                showCheckin = true
                            }
                            DatePickerButton(label: checkout.isEmpty ? "📅 Check-out" : "📅 \(checkout)", isSelected: !checkout.isEmpty) {
                                showCheckout = true
                            }
                        }
                        // Total
                        if !checkin.isEmpty && !checkout.isEmpty {
                            HStack {
                                Text("Total").foregroundColor(theme.secondaryTextColor)
                                Spacer()
                                Text(String(format: "%.0f ₽ (3 nights)", price * 3)).font(.system(size: 18, weight: .bold)).foregroundColor(theme.accentColor)
                            }
                        }
                        // Book button
                        Button(action: {
                            if checkin.isEmpty || checkout.isEmpty { return }
                            bookRental()
                        }) {
                            Text(booked ? "✓ Booking Confirmed!" : "Book Now").frame(maxWidth: .infinity).frame(height: 52)
                                .background(booked ? Color.green : (checkin.isEmpty || checkout.isEmpty ? Color.gray : theme.accentColor))
                                .foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                        }
                        .disabled(checkin.isEmpty || checkout.isEmpty || booked)
                    }.padding(16)
                    Spacer().frame(height: 40)
                }
            }
        }
        .sheet(isPresented: $showCheckin) {
            DatePickerSheet(title: "Check-in", selectedDate: $checkin).environmentObject(themeManager)
        }
        .sheet(isPresented: $showCheckout) {
            DatePickerSheet(title: "Check-out", selectedDate: $checkout).environmentObject(themeManager)
        }
    }
    
    func bookRental() {
        let body: [String: Any] = ["checkIn": checkin, "checkOut": checkout]
        NetworkService.shared.post("/rentals/\(rental.id)/book", body: body) { (_: Result<[String: String], Error>) in
            DispatchQueue.main.async { booked = true }
        }
    }
}

struct DatePickerButton: View {
    @EnvironmentObject var themeManager: ThemeManager
    let label: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(label).frame(maxWidth: .infinity).frame(height: 52)
                .background(themeManager.currentTheme.surfaceColor)
                .foregroundColor(isSelected ? themeManager.currentTheme.textColor : themeManager.currentTheme.secondaryTextColor)
                .cornerRadius(12).font(.system(size: 14))
        }
    }
}

struct DatePickerSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let title: String
    @Binding var selectedDate: String
    @State private var date = Date()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 20) {
                Text(title).font(.system(size: 20, weight: .bold)).foregroundColor(theme.textColor).padding(.top, 20)
                DatePicker("", selection: $date, in: Date()..., displayedComponents: .date)
                    .datePickerStyle(.graphical).accentColor(theme.accentColor).padding(.horizontal)
                Button(action: {
                    let f = DateFormatter(); f.dateFormat = "dd.MM.yyyy"
                    selectedDate = f.string(from: date); dismiss()
                }) {
                    Text("Confirm").frame(maxWidth: .infinity).frame(height: 52)
                        .background(theme.accentColor).foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                }.padding(.horizontal, 20)
                Spacer()
            }
        }
    }
}

struct RentalMapView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        let html = """
        <!DOCTYPE html><html><head>
        <meta name='viewport' content='width=device-width,initial-scale=1'>
        <link rel='stylesheet' href='https://unpkg.com/leaflet@1.9.4/dist/leaflet.css'/>
        <script src='https://unpkg.com/leaflet@1.9.4/dist/leaflet.js'></script>
        <style>*{margin:0;padding:0}#map{width:100vw;height:180px}</style></head><body>
        <div id='map'></div><script>
        var map=L.map('map',{zoomControl:false,dragging:false}).setView([55.7558,37.6173],13);
        L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',{subdomains:'abcd',maxZoom:19}).addTo(map);
        L.marker([55.7558,37.6173]).addTo(map).bindPopup('Property').openPopup();
        </script></body></html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://nexacity.app"))
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
