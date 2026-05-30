import Foundation
import Combine

class AuthViewModel: ObservableObject {
    @Published var isLoggedIn = SessionManager.shared.isLoggedIn
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func login(email: String, password: String) {
        isLoading = true; errorMessage = nil
        NetworkService.shared.post("/auth/login", body: ["email": email, "password": password]) { [weak self] (result: Result<AuthResult, Error>) in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let auth):
                    SessionManager.shared.accessToken = auth.accessToken
                    SessionManager.shared.userName = auth.user?.name
                    SessionManager.shared.userEmail = auth.user?.email
                    SessionManager.shared.userId = auth.user?.id
                    self?.isLoggedIn = true
                case .failure(let e): self?.errorMessage = e.localizedDescription
                }
            }
        }
    }
    
    func register(name: String, email: String, password: String) {
        isLoading = true; errorMessage = nil
        NetworkService.shared.post("/auth/register", body: ["name": name, "email": email, "password": password]) { [weak self] (result: Result<AuthResult, Error>) in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let auth):
                    SessionManager.shared.accessToken = auth.accessToken
                    SessionManager.shared.userName = auth.user?.name
                    self?.isLoggedIn = true
                case .failure(let e): self?.errorMessage = e.localizedDescription
                }
            }
        }
    }
    
    func logout() { SessionManager.shared.logout(); isLoggedIn = false }
}
