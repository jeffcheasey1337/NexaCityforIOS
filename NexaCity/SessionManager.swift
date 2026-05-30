import Foundation
import KeychainSwift

class SessionManager: ObservableObject {
    static let shared = SessionManager()
    private let keychain = KeychainSwift()
    
    var accessToken: String? {
        get { keychain.get("access_token") }
        set { if let v = newValue { keychain.set(v, forKey: "access_token") } else { keychain.delete("access_token") } }
    }
    var userName: String? {
        get { UserDefaults.standard.string(forKey: "user_name") }
        set { UserDefaults.standard.set(newValue, forKey: "user_name") }
    }
    var userEmail: String? {
        get { UserDefaults.standard.string(forKey: "user_email") }
        set { UserDefaults.standard.set(newValue, forKey: "user_email") }
    }
    var userId: Int? {
        get { UserDefaults.standard.object(forKey: "user_id") as? Int }
        set { UserDefaults.standard.set(newValue, forKey: "user_id") }
    }
    var isLoggedIn: Bool { accessToken != nil }
    func logout() { keychain.clear(); UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!) }
}
