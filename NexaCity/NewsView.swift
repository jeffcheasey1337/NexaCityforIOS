import SwiftUI

struct NewsArticle: Codable, Identifiable {
    let id: Int
    let title: String
    let category: String
    let author: String
    let date: String
    let summary: String
    let imageUrl: String
    let readTimeMin: Int
}

struct NewsResponse: Codable {
    let news: [NewsArticle]
}

class NewsViewModel: ObservableObject {
    @Published var articles: [NewsArticle] = []
    @Published var isLoading = true
    @Published var errorMessage: String? = nil
    @Published var selectedCategory = "All"
    let categories = ["All", "Delivery", "Taxi", "Food", "Rental", "Promo", "Tech"]
    var filtered: [NewsArticle] {
        selectedCategory == "All" ? articles : articles.filter { $0.category == selectedCategory }
    }
    func load() {
        isLoading = true
        errorMessage = nil
        let jsonString = """
        {"news":[{"id":1,"title":"NexaCity launches new delivery zones","category":"Delivery","author":"NexaCity Team","date":"2026-05-01","summary":"We expanded delivery coverage to 12 new districts, bringing faster service to more customers.","imageUrl":"https://picsum.photos/seed/news1/400/200","readTimeMin":3},{"id":2,"title":"Electric taxi fleet now available","category":"Taxi","author":"Transport Dept","date":"2026-04-28","summary":"Our new electric taxi fleet is fully operational. Book an eco-friendly ride at no extra cost.","imageUrl":"https://picsum.photos/seed/news2/400/200","readTimeMin":2},{"id":3,"title":"Top 5 restaurants this week","category":"Food","author":"Food Editor","date":"2026-04-25","summary":"Discover the highest-rated restaurants in NexaCity this week. From sushi to burgers, something for everyone.","imageUrl":"https://picsum.photos/seed/news3/400/200","readTimeMin":4},{"id":4,"title":"Rental prices drop 15% in May","category":"Rental","author":"Real Estate","date":"2026-04-22","summary":"Average nightly rates have dropped by 15% across all property types in our catalogue.","imageUrl":"https://picsum.photos/seed/news4/400/200","readTimeMin":3},{"id":5,"title":"NexaCoins loyalty program update","category":"Promo","author":"Marketing","date":"2026-04-18","summary":"Earn double NexaCoins on all orders placed this weekend. Redeem for discounts on future purchases.","imageUrl":"https://picsum.photos/seed/news5/400/200","readTimeMin":2},{"id":6,"title":"iOS app gets major redesign","category":"Tech","author":"Dev Team","date":"2026-04-15","summary":"Our iOS app received a full visual overhaul with improved navigation, dark mode and faster load times.","imageUrl":"https://picsum.photos/seed/news6/400/200","readTimeMin":5}]}
        """
        do {
            let data = Data(jsonString.utf8)
            let decoded = try JSONDecoder().decode(NewsResponse.self, from: data)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.articles = decoded.news
                self.isLoading = false
            }
        } catch {
            self.errorMessage = "JSON error: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
}

struct NewsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var vm = NewsViewModel()
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("News")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.textColor)
                    Spacer()
                    Button(action: { vm.load() }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(theme.accentColor)
                            .font(.system(size: 18))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(vm.categories, id: \.self) { cat in
                            Button(action: { vm.selectedCategory = cat }) {
                                Text(cat)
                                    .font(.system(size: 13, weight: .medium))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(vm.selectedCategory == cat ? theme.accentColor : theme.surfaceColor)
                                    .foregroundColor(vm.selectedCategory == cat ? .white : theme.secondaryTextColor)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 12)
                if vm.isLoading {
                    Spacer()
                    ProgressView().tint(theme.accentColor).scaleEffect(1.4)
                    Spacer()
                } else if let err = vm.errorMessage {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle").font(.system(size: 40)).foregroundColor(.orange)
                        Text(err).foregroundColor(theme.secondaryTextColor).multilineTextAlignment(.center).padding(.horizontal, 32)
                    }
                    Spacer()
                } else if vm.filtered.isEmpty {
                    Spacer()
                    Text("No articles in this category").foregroundColor(theme.secondaryTextColor)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(vm.filtered) { article in
                                NewsCard(article: article)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
        }
        .onAppear { vm.load() }
    }
}

struct NewsCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let article: NewsArticle
    @State private var expanded = false
    var theme: ThemeManager.AppTheme { themeManager.currentTheme }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AsyncImage(url: URL(string: article.imageUrl)) { img in
                img.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(theme.surfaceColor)
                    .overlay(ProgressView().tint(theme.accentColor))
            }
            .frame(height: 160)
            .clipped()
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(article.category)
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(theme.accentColor.opacity(0.15))
                        .foregroundColor(theme.accentColor)
                        .cornerRadius(6)
                    Spacer()
                    Label("\(article.readTimeMin) min", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(theme.secondaryTextColor)
                }
                Text(article.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(theme.textColor)
                    .lineLimit(2)
                Text(article.summary)
                    .font(.system(size: 13))
                    .foregroundColor(theme.secondaryTextColor)
                    .lineLimit(expanded ? nil : 2)
                HStack {
                    Label(article.author, systemImage: "person.circle")
                        .font(.caption)
                        .foregroundColor(theme.secondaryTextColor)
                    Spacer()
                    Button(action: { withAnimation { expanded.toggle() } }) {
                        Text(expanded ? "Show less" : "Read more")
                            .font(.caption)
                            .foregroundColor(theme.accentColor)
                    }
                }
            }
            .padding(14)
        }
        .background(theme.surfaceColor)
        .cornerRadius(16)
    }
}
