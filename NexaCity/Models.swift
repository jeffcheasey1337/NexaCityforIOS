import Foundation

struct ApiResponse<T: Codable>: Codable {
    let success: Bool
    let message: String?
    let data: T?
}

struct AuthResult: Codable {
    let accessToken: String
    let refreshToken: String?
    let user: UserModel?
}

struct UserModel: Codable {
    let id: Int?
    let name: String?
    let email: String?
    let phone: String?
    let level: Int?
    let nexaCoins: Int?
    let avatarUrl: String?
    let role: String?
}

struct ProductModel: Codable, Identifiable {
    let id: Int
    let title: String?
    let name: String?
    let imageUrl: String?
    let price: Double
    let oldPrice: Double?
    let brand: String?
    let category: String?
    var displayName: String { title ?? name ?? "Product" }
}

struct RestaurantModel: Codable, Identifiable {
    let id: Int
    let name: String
    let imageUrl: String?
    let cuisineType: String?
    let rating: Double?
    let deliveryTimeMin: Int?
    let deliveryTimeMax: Int?
    let deliveryFee: Double?
    let minOrder: Double?
}

struct MenuItemModel: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    let imageUrl: String?
    let price: Double
    let weightGrams: Int?
}

struct OrderModel: Codable, Identifiable {
    let id: Int
    let status: String?
    let paymentMethod: String?
    let deliveryAddress: String?
    let totalAmount: Double?
    let total: Double?
    let createdAt: String?
    let items: [OrderItemModel]?
    var displayTotal: Double { total ?? totalAmount ?? 0 }
    var displayAddress: String { deliveryAddress ?? "" }
}

struct OrderItemModel: Codable, Identifiable {
    let id: Int
    let productId: Int?
    let productTitle: String?
    let price: Double
    let quantity: Int
    var subtotal: Double { price * Double(quantity) }
}

struct RentalModel: Codable, Identifiable {
    let id: Int
    let title: String
    let description: String?
    let imageUrl: String?
    let type: String?
    let address: String?
    let pricePerDay: Double?
    let rooms: Int?
    let maxGuests: Int?
}

struct CourseModel: Codable, Identifiable {
    let id: Int
    let title: String
    let description: String?
    let imageUrl: String?
    let category: String?
    let level: String?
    let price: Double?
    let rating: Double?
    let studentsCount: Int?
    let isFree: Bool?
}

struct EventModel: Codable, Identifiable {
    let id: Int
    let title: String
    let description: String?
    let imageUrl: String?
    let type: String?
    let city: String?
    let price: Double?
    let eventDate: String?
}

struct CartItem: Identifiable {
    let id = UUID()
    let product: ProductModel
    var quantity: Int
    var subtotal: Double { product.price * Double(quantity) }
}

struct TaxiRide: Codable, Identifiable {
    let id: Int
    let status: String?
    let fromAddress: String?
    let toAddress: String?
    let price: Double?
    let carClass: String?
}
