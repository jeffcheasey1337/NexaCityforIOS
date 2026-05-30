import Foundation
import Alamofire

class NetworkService {
    static let shared = NetworkService()
    let baseURL = "http://192.168.75.1:8080/api/v1"
    
    private var headers: HTTPHeaders {
        var h = HTTPHeaders()
        if let token = SessionManager.shared.accessToken {
            h.add(.authorization(bearerToken: token))
        }
        return h
    }
    
    func request<T: Codable>(_ path: String, method: HTTPMethod = .get, parameters: Parameters? = nil, completion: @escaping (Result<T, Error>) -> Void) {
        let url = baseURL + path
        AF.request(url, method: method, parameters: parameters, encoding: method == .get ? URLEncoding.default : JSONEncoding.default, headers: headers)
            .responseDecodable(of: ApiResponse<T>.self) { response in
                switch response.result {
                case .success(let apiResponse):
                    if let data = apiResponse.data {
                        completion(.success(data))
                    } else {
                        completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: apiResponse.message ?? "No data"])))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    func post<T: Codable>(_ path: String, body: [String: Any], completion: @escaping (Result<T, Error>) -> Void) {
        let url = baseURL + path
        AF.request(url, method: .post, parameters: body, encoding: JSONEncoding.default, headers: headers)
            .responseDecodable(of: ApiResponse<T>.self) { response in
                switch response.result {
                case .success(let apiResponse):
                    if let data = apiResponse.data { completion(.success(data)) }
                    else { completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: apiResponse.message ?? "Error"]))) }
                case .failure(let error): completion(.failure(error))
                }
            }
    }
}
