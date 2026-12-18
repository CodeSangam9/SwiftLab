import Foundation

enum APIError: LocalizedError {
    case invalidResponse
    case httpError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpError(let code):
            return "The request failed with HTTP status \(code)."
            
        }
    }
}


final class APIService {
    private let baseURL = URL(string: "https://jsonplaceholder.typicode.com/users")!
    
    func fetchUsers() async throws -> [User] {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "GET"
        return try await send(request, decode: [User].self)
    }
    
    func createUser(name: String, active: Bool) async throws -> User {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(UserPayload(name: name, active: active))
        return try await send(request, decode: User.self)
    }
    
    func updateUser(id: Int, name: String, active: Bool) async throws -> User {
        let url = baseURL.appendingPathComponent(String(id))
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(UserPayload(name: name, active: active))
        return try await send(request, decode: User.self)
    }
    
    func deleteUser(id: Int) async throws {
        let url = baseURL.appendingPathComponent(String(id))
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        let (_, response) = try await URLSession.shared.data(for: request)
        try validate(response)
    }
    
    private func send < T: Decodable > (_ request: URLRequest, decode type: T.Type) async throws -> T{
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    private func validate (_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            throw APIError.httpError(http.statusCode)
        }
    }
}
