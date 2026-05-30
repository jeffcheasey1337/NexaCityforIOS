import SwiftUI
import WebKit

struct TaxiView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var destination = ""
    @State private var selectedClass = 0
    @State private var price = 249.0
    @State private var distance = ""
    @State private var eta = "5 min"
    @State private var showFound = false
    @State private var suggestions: [String] = []
    @State private var searchTask: DispatchWorkItem?
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    let classes = [("🚗","Economy",249.0),("🚙","Comfort",399.0),("🏎️","Business",699.0),("🚐","Minivan",599.0)]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Map
            MapWebView(onTap: { lat, lng in
                reverseGeocode(lat: lat, lng: lng)
            })
            .ignoresSafeArea()
            // Top card
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Circle().fill(Color.green).frame(width: 10, height: 10)
                        Text("My location").foregroundColor(theme.secondaryTextColor).font(.system(size: 15))
                        Spacer()
                    }
                    Divider().background(Color.gray.opacity(0.3))
                    HStack(spacing: 10) {
                        Circle().fill(Color.red).frame(width: 10, height: 10)
                        TextField("Where to?", text: $destination, onEditingChanged: { _ in }, onCommit: {})
                            .foregroundColor(theme.textColor).font(.system(size: 15))
                            .onChange(of: destination) { val in
                                searchTask?.cancel()
                                let task = DispatchWorkItem { searchAddress(val) }
                                searchTask = task
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: task)
                            }
                        Spacer()
                    }
                }
                .padding(16).background(theme.bgColor.opacity(0.95)).cornerRadius(16)
                .shadow(color: .black.opacity(0.2), radius: 8)
                .padding(.horizontal, 16).padding(.top, 56)
                // Suggestions
                if !suggestions.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(suggestions, id: \.self) { s in
                            Text(s).foregroundColor(theme.textColor).font(.system(size: 14))
                                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                .background(theme.surfaceColor)
                                .onTapGesture { destination = s; suggestions = [] }
                            Divider().background(Color.gray.opacity(0.3))
                        }
                    }
                    .cornerRadius(12).shadow(radius: 4).padding(.horizontal, 16)
                }
                Spacer()
            }
            // Bottom panel
            VStack(spacing: 12) {
                // Car classes
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(classes.indices, id: \.self) { i in
                            let c = classes[i]
                            VStack(spacing: 4) {
                                Text(c.0).font(.system(size: 28))
                                Text(c.1).font(.system(size: 12)).foregroundColor(selectedClass == i ? .white : theme.textColor)
                                Text("\(Int(c.2)) ₽").font(.system(size: 11, weight: .bold)).foregroundColor(selectedClass == i ? .white : theme.accentColor)
                            }
                            .frame(width: 80, height: 80)
                            .background(selectedClass == i ? theme.accentColor : theme.surfaceColor)
                            .cornerRadius(12)
                            .onTapGesture { selectedClass = i; price = c.2 }
                        }
                    }.padding(.horizontal, 16)
                }
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "%.0f ₽", price)).font(.system(size: 24, weight: .bold)).foregroundColor(Color.green)
                        Text("Driver arrives in \(eta)").foregroundColor(theme.secondaryTextColor).font(.caption)
                    }
                    Spacer()
                    Text(distance).foregroundColor(theme.textColor).font(.system(size: 15))
                }
                .padding(.horizontal, 16)
                Button(action: { if !destination.isEmpty { showFound = true } }) {
                    Text("Book Taxi").frame(maxWidth: .infinity).frame(height: 52)
                        .background(destination.isEmpty ? Color.gray : theme.accentColor)
                        .foregroundColor(.white).cornerRadius(12).font(.system(size: 17, weight: .bold))
                }
                .disabled(destination.isEmpty).padding(.horizontal, 16)
            }
            .padding(.vertical, 16).background(theme.bgColor.opacity(0.97))
            .cornerRadius(20).shadow(color: .black.opacity(0.2), radius: 8)
        }
        .sheet(isPresented: $showFound) {
            TaxiFoundSheet(cls: classes[selectedClass].1, price: price, from: "My location", to: destination)
                .environmentObject(themeManager)
        }
    }
    
    func searchAddress(_ q: String) {
        guard q.count > 2 else { suggestions = []; return }
        let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q
        let url = URL(string: "https://nominatim.openstreetmap.org/search?q=\(encoded)+Moscow&format=json&limit=5&accept-language=ru")!
        var req = URLRequest(url: url)
        req.setValue("NexaCity/1.0", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data, let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return }
            let names = arr.compactMap { item -> String? in
                guard let name = item["display_name"] as? String else { return nil }
                let parts = name.components(separatedBy: ", ")
                return parts.prefix(2).joined(separator: ", ")
            }
            DispatchQueue.main.async { suggestions = names }
        }.resume()
    }
    
    func reverseGeocode(lat: Double, lng: Double) {
        let url = URL(string: "https://nominatim.openstreetmap.org/reverse?lat=\(lat)&lon=\(lng)&format=json&accept-language=ru")!
        var req = URLRequest(url: url)
        req.setValue("NexaCity/1.0", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let name = json["display_name"] as? String else { return }
            let parts = name.components(separatedBy: ", ")
            DispatchQueue.main.async {
                destination = parts.prefix(2).joined(separator: ", ")
                suggestions = []
                let dist = Double.random(in: 2...15)
                distance = String(format: "%.1f km", dist)
                eta = "\(Int(dist * 2)) min"
                price = classes[selectedClass].2 + dist * 15
            }
        }.resume()
    }
}

struct MapWebView: UIViewRepresentable {
    let onTap: (Double, Double) -> Void
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.userContentController.add(context.coordinator, name: "mapTap")
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        let html = """
        <!DOCTYPE html><html><head>
        <meta name='viewport' content='width=device-width,initial-scale=1'>
        <link rel='stylesheet' href='https://unpkg.com/leaflet@1.9.4/dist/leaflet.css'/>
        <script src='https://unpkg.com/leaflet@1.9.4/dist/leaflet.js'></script>
        <style>*{margin:0;padding:0}#map{width:100vw;height:100vh}</style></head><body>
        <div id='map'></div><script>
        var map=L.map('map').setView([55.7558,37.6173],13);
        L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',{subdomains:'abcd',maxZoom:19}).addTo(map);
        var fromIcon=L.divIcon({html:'<div style="width:12px;height:12px;background:#4CAF50;border-radius:50%;border:2px solid white"></div>',iconSize:[12,12]});
        var toIcon=L.divIcon({html:'<div style="width:12px;height:12px;background:#FF3B30;border-radius:50%;border:2px solid white"></div>',iconSize:[12,12]});
        L.marker([55.7558,37.6173],{icon:fromIcon}).addTo(map).bindPopup('Your location').openPopup();
        var toM=null,line=null;
        map.on('click',function(e){
          if(toM)map.removeLayer(toM);if(line)map.removeLayer(line);
          toM=L.marker(e.latlng,{icon:toIcon}).addTo(map);
          line=L.polyline([[55.7558,37.6173],e.latlng],{color:'#2979FF',weight:3,dashArray:'5,10'}).addTo(map);
          window.webkit.messageHandlers.mapTap.postMessage(e.latlng.lat+'|'+e.latlng.lng);
        });
        </script></body></html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://nexacity.app"))
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onTap: onTap) }
    class Coordinator: NSObject, WKScriptMessageHandler {
        let onTap: (Double, Double) -> Void
        init(onTap: @escaping (Double, Double) -> Void) { self.onTap = onTap }
        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? String else { return }
            let parts = body.split(separator: "|").compactMap { Double($0) }
            if parts.count == 2 { onTap(parts[0], parts[1]) }
        }
    }
}

struct TaxiFoundSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let cls: String; let price: Double; let from: String; let to: String
    @State private var timeRemaining = 5 * 60
    @State private var showTracking = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack { theme.bgColor.ignoresSafeArea()
            VStack(spacing: 20) {
                // Driver
                HStack(spacing: 16) {
                    Text("👨‍✈️").font(.system(size: 48)).frame(width: 70, height: 70).background(theme.surfaceColor).cornerRadius(12)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Aleksey").font(.system(size: 18, weight: .bold)).foregroundColor(theme.textColor)
                        HStack { Text("⭐").font(.system(size: 13)); Text("4.9").foregroundColor(Color(hex:"FFD700")); Text("• Toyota Camry").foregroundColor(theme.secondaryTextColor) }.font(.system(size: 13))
                        Text("А123ВС777").foregroundColor(theme.accentColor).font(.system(size: 13, weight: .bold))
                    }
                    Spacer()
                    VStack { Text("\(timeRemaining/60)").font(.system(size: 32, weight: .bold)).foregroundColor(Color.green); Text("min").foregroundColor(theme.secondaryTextColor).font(.caption) }
                }
                .padding(16).background(theme.surfaceColor).cornerRadius(16)
                // Class + price
                HStack {
                    Text(cls).padding(.horizontal, 12).padding(.vertical, 4).background(theme.accentColor).foregroundColor(.white).cornerRadius(8).font(.system(size: 13))
                    Text(String(format: "%.0f ₽", price)).font(.system(size: 18, weight: .bold)).foregroundColor(Color.green)
                    Spacer()
                }
                // Route
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Circle().fill(Color.green).frame(width: 10, height: 10); Text(from).foregroundColor(theme.textColor).font(.system(size: 14)) }
                    HStack { Circle().fill(Color.red).frame(width: 10, height: 10); Text(to).foregroundColor(theme.textColor).font(.system(size: 14)) }
                }
                .padding(14).background(theme.surfaceColor).cornerRadius(12)
                // Timer
                HStack {
                    Text("Driver is on the way").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                    Spacer()
                    Text(String(format: "%02d:%02d", timeRemaining/60, timeRemaining%60)).font(.system(size: 20, weight: .bold)).foregroundColor(theme.accentColor)
                }
                .padding(14).background(theme.surfaceColor).cornerRadius(12)
                Spacer()
                HStack(spacing: 12) {
                    Button(action: { dismiss() }) {
                        Text("Cancel").frame(maxWidth: .infinity).frame(height: 52)
                            .background(theme.surfaceColor).foregroundColor(Color.red).cornerRadius(12).font(.system(size: 15, weight: .bold))
                    }
                    Button(action: { showTracking = true }) {
                        Text("📞 Track").frame(maxWidth: .infinity).frame(height: 52)
                            .background(theme.accentColor).foregroundColor(.white).cornerRadius(12).font(.system(size: 15, weight: .bold))
                    }
                }
            }
            .padding(20)
        }
        .onReceive(timer) { _ in if timeRemaining > 0 { timeRemaining -= 1 } }
        .sheet(isPresented: $showTracking) {
            TaxiTrackingView(cls: cls, price: price, from: from, to: to).environmentObject(themeManager)
        }
    }
}

struct TaxiTrackingView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    let cls: String; let price: Double; let from: String; let to: String
    @State private var timeRemaining = 25 * 60
    @State private var statusIndex = 0
    let statuses = ["✅ Driver found! Coming to you","🚗 3 minutes away","🚗 Driver arrived!","📍 On the way","✅ You arrived!"]
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    
    var body: some View {
        ZStack { theme.bgColor.ignoresSafeArea()
            VStack(spacing: 0) {
                Text(statuses[min(statusIndex, statuses.count-1)]).font(.system(size: 15, weight: .bold)).foregroundColor(Color.green).padding(16)
                TrackingMapView(progress: Double(25*60 - timeRemaining) / Double(25*60))
                    .frame(height: 250)
                HStack {
                    Text("Estimated arrival").foregroundColor(theme.secondaryTextColor).font(.system(size: 13))
                    Spacer()
                    Text(timeRemaining > 0 ? String(format: "%02d:%02d", timeRemaining/60, timeRemaining%60) : "Arrived!")
                        .font(.system(size: 20, weight: .bold)).foregroundColor(theme.accentColor)
                }
                .padding(14).background(theme.surfaceColor)
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Circle().fill(Color.green).frame(width: 10, height: 10); Text(from).foregroundColor(theme.textColor).font(.system(size: 14)) }
                    HStack { Circle().fill(Color.red).frame(width: 10, height: 10); Text(to).foregroundColor(theme.textColor).font(.system(size: 14)) }
                    HStack { Text(cls + " • Toyota Camry А123ВС777").foregroundColor(theme.secondaryTextColor).font(.caption); Spacer(); Text(String(format: "%.0f ₽", price)).foregroundColor(theme.accentColor).font(.system(size: 16, weight: .bold)) }
                }.padding(14).background(theme.surfaceColor)
                HStack(spacing: 12) {
                    Text("👨‍✈️").font(.system(size: 32)).frame(width: 52, height: 52).background(theme.surfaceColor).cornerRadius(12)
                    VStack(alignment: .leading) { Text("Aleksey").foregroundColor(theme.textColor).fontWeight(.bold); Text("⭐ 4.9 • 1,243 trips").foregroundColor(theme.secondaryTextColor).font(.caption) }
                    Spacer()
                    HStack(spacing: 8) {
                        Text("📞").frame(width: 44, height: 44).background(theme.accentColor).cornerRadius(10).font(.system(size: 20))
                        Text("💬").frame(width: 44, height: 44).background(theme.surfaceColor).cornerRadius(10).font(.system(size: 20))
                    }
                }.padding(14).background(theme.surfaceColor)
                Spacer()
                Button(action: { dismiss() }) {
                    Text("Cancel Ride").frame(maxWidth: .infinity).frame(height: 52).background(theme.surfaceColor).foregroundColor(Color.red).cornerRadius(12).font(.system(size: 15, weight: .bold))
                }.padding(16)
            }
        }
        .onReceive(timer) { _ in
            if timeRemaining > 0 { timeRemaining -= 1 }
            let elapsed = 25*60 - timeRemaining
            if elapsed < 5*60 { statusIndex = 0 }
            else if elapsed < 8*60 { statusIndex = 1 }
            else if elapsed < 10*60 { statusIndex = 2 }
            else if elapsed < 23*60 { statusIndex = 3 }
            else { statusIndex = 4 }
        }
    }
}

struct TrackingMapView: UIViewRepresentable {
    let progress: Double
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let fromLat = 55.748, fromLng = 37.610
        let pickLat = 55.7558, pickLng = 37.6173
        let toLat = 55.762, toLng = 37.625
        let dLat: Double, dLng: Double
        if progress < 0.3 { let p = progress/0.3; dLat = fromLat+(pickLat-fromLat)*p; dLng = fromLng+(pickLng-fromLng)*p }
        else if progress < 0.4 { dLat = pickLat; dLng = pickLng }
        else { let p = (progress-0.4)/0.6; dLat = pickLat+(toLat-pickLat)*p; dLng = pickLng+(toLng-pickLng)*p }
        let html = """
        <!DOCTYPE html><html><head>
        <meta name='viewport' content='width=device-width,initial-scale=1'>
        <link rel='stylesheet' href='https://unpkg.com/leaflet@1.9.4/dist/leaflet.css'/>
        <script src='https://unpkg.com/leaflet@1.9.4/dist/leaflet.js'></script>
        <style>*{margin:0;padding:0}#map{width:100vw;height:250px}</style></head><body>
        <div id='map'></div><script>
        var map=L.map('map',{zoomControl:false}).setView([\(dLat),\(dLng)],14);
        L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',{subdomains:'abcd',maxZoom:19}).addTo(map);
        var carIcon=L.divIcon({html:'<div style="font-size:22px">🚗</div>',iconSize:[28,28]});
        var gIcon=L.divIcon({html:'<div style="width:12px;height:12px;background:#4CAF50;border-radius:50%;border:2px solid white"></div>',iconSize:[12,12]});
        var rIcon=L.divIcon({html:'<div style="width:12px;height:12px;background:#FF3B30;border-radius:50%;border:2px solid white"></div>',iconSize:[12,12]});
        L.marker([\(pickLat),\(pickLng)],{icon:gIcon}).addTo(map);
        L.marker([\(toLat),\(toLng)],{icon:rIcon}).addTo(map);
        L.polyline([[\(pickLat),\(pickLng)],[\(toLat),\(toLng)]],{color:'#2979FF',weight:3,dashArray:'5,10'}).addTo(map);
        L.marker([\(dLat),\(dLng)],{icon:carIcon}).addTo(map);
        </script></body></html>
        """
        uiView.loadHTMLString(html, baseURL: URL(string: "https://nexacity.app"))
    }
}
